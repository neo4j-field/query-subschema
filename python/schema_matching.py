import re
import time
import json
from typing import Dict, List, Set, Tuple
from dataclasses import dataclass
from collections import defaultdict
import numpy as np
from sentence_transformers import SentenceTransformer
from sklearn.metrics.pairwise import cosine_similarity

@dataclass
class SchemaElement:
    """Represents a node or relationship in the schema"""
    element_type: str  # 'node' or 'relationship'
    name: str
    properties: List[str]
    description: str = ""
    relationship_properties: Dict[str, List[str]] = None

class SchemaParser:
    """Parse the LLM-friendly schema format"""
    
    def __init__(self, schema_text: str):
        self.nodes = {}
        self.relationships = []
        self.parse_schema(schema_text)
    
    def parse_schema(self, schema_text: str):
        if "Node properties:" in schema_text:
            parts = schema_text.split("Relationship properties:")
            if len(parts) >= 1:
                self.parse_node_properties_section(parts[0])
            if len(parts) >= 2:
                self.parse_relationship_section(parts[1])
        else:
            self.parse_old_format(schema_text)
    
    def parse_node_properties_section(self, node_section: str):
        """Parse: Node properties: node_name {prop1: TYPE, prop2: TYPE} ..."""
        content = node_section.replace("Node properties:", "").strip()
        node_pattern = r'(\w+)\s*\{([^}]+)\}'
        matches = re.findall(node_pattern, content)
        
        for node_name, props_str in matches:
            properties = []
            prop_matches = re.findall(r'(\w+):\s*\w+', props_str)
            properties = [prop_name for prop_name in prop_matches]
            
            self.nodes[node_name] = SchemaElement(
                element_type="node",
                name=node_name,
                properties=properties,
                description=f"Node representing {node_name.replace('_', ' ')}"
            )
    
    def parse_relationship_section(self, rel_section: str):
        """Parse relationship section with relationship properties and traversals"""
        rel_properties = {}
        
        if "The relationships:" in rel_section:
            parts = rel_section.split("The relationships:")
            if len(parts) >= 2:
                props_section = parts[0].strip()
                rel_properties = self.parse_relationship_properties(props_section)
                rel_content = parts[1].strip()
            else:
                rel_content = rel_section.strip()
        else:
            rel_content = rel_section.strip()
        
        rel_pattern = r'\(:([^)]+)\)-\[:([^\]]+)\]->\(:([^)]+)\)'
        matches = re.findall(rel_pattern, rel_content)
        
        for source, rel_type, target in matches:
            rel_props = rel_properties.get(rel_type, [])
            
            self.relationships.append({
                'source': source,
                'relationship': rel_type,
                'target': target,
                'properties': rel_props,
                'description': f"{source} {rel_type.lower()} {target}"
            })
    
    def parse_relationship_properties(self, props_section: str):
        """Parse relationship properties: REL_NAME {prop1: TYPE, prop2: TYPE}"""
        rel_properties = {}
        rel_prop_pattern = r'(\w+)\s*\{([^}]+)\}'
        matches = re.findall(rel_prop_pattern, props_section)
        
        for rel_name, props_str in matches:
            properties = []
            prop_matches = re.findall(r'(\w+):\s*\w+(?:\s*\w+)*', props_str)
            properties = [prop_name for prop_name in prop_matches]
            rel_properties[rel_name] = properties
        
        return rel_properties
    
    def parse_old_format(self, schema_text: str):
        """Fallback parser for old format"""
        lines = schema_text.strip().split('\n')
        current_section = None
        
        for line in lines:
            line = line.strip()
            if not line:
                continue
                
            if line.startswith("Node Labels"):
                current_section = "nodes"
                continue
            elif line.startswith("Relationship traversal"):
                current_section = "relationships"
                continue
            
            if current_section == "nodes" and line.startswith("(:"):
                self.parse_old_node_line(line)
            elif current_section == "relationships" and line.startswith("(:"):
                self.parse_old_relationship_line(line)
    
    def parse_old_node_line(self, line: str):
        """Parse old format: (:node_name): [prop1:'String',prop2:'Integer',...]"""
        match = re.match(r'\(:([^)]+)\):\s*\[([^\]]+)\]', line)
        if match:
            node_name = match.group(1)
            props_str = match.group(2)
            properties = [prop.split(':')[0].strip() for prop in props_str.split(',')]
            
            self.nodes[node_name] = SchemaElement(
                element_type="node",
                name=node_name,
                properties=properties,
                description=f"Node representing {node_name.replace('_', ' ')}"
            )
    
    def parse_old_relationship_line(self, line: str):
        """Parse old format: (:source)-[:REL_TYPE]->(:target)"""
        match = re.match(r'\(:([^)]+)\)-\[:([^\]]+)\]->\(:([^)]+)\)', line)
        if match:
            source, rel_type, target = match.groups()
            self.relationships.append({
                'source': source,
                'relationship': rel_type,
                'target': target,
                'description': f"{source} {rel_type.lower()} {target}"
            })


class StringMatcher:
    """Approach 1: String and regex-based matching"""
    
    def __init__(self, schema_parser: SchemaParser):
        self.schema = schema_parser
        self.keyword_map = self.build_keyword_map()
        self.relationship_properties = getattr(schema_parser, 'relationship_properties', {})
    
    def split_camel_case(self, name: str) -> List[str]:
        """Split camelCase and PascalCase into individual words.
        
        Examples:
            'ChangePhone' -> ['Change', 'Phone']
            'AddExternalAccount' -> ['Add', 'External', 'Account']
            'HighRiskJurisdiction' -> ['High', 'Risk', 'Jurisdiction']
            'IP' -> ['IP']
            'ISP' -> ['ISP']
        """
        # Handle consecutive capitals (acronyms) properly
        # Insert space before capitals that are followed by lowercase
        # or before capitals that follow lowercase
        words = re.sub(r'([a-z])([A-Z])', r'\1 \2', name)  # camelCase split
        words = re.sub(r'([A-Z]+)([A-Z][a-z])', r'\1 \2', words)  # Handle acronyms like 'XMLParser'
        return words.split()
    
    def build_keyword_map(self) -> Dict[str, Set[str]]:
        """Build mapping from keywords to schema elements"""
        keyword_map = defaultdict(set)
        
        for node_name in self.schema.nodes.keys():
            # Add exact name (lowercase)
            keyword_map[node_name.lower()].add(node_name)
            
            # Split on underscores
            underscore_words = node_name.replace('_', ' ').split()
            for word in underscore_words:
                if len(word) > 2:
                    keyword_map[word.lower()].add(node_name)
            
            # Split on camelCase/PascalCase
            camel_words = self.split_camel_case(node_name)
            for word in camel_words:
                if len(word) > 2:
                    keyword_map[word.lower()].add(node_name)
            
            # Also add consecutive word pairs for compound matching
            # e.g., "ChangePhone" -> "change phone" as a phrase
            if len(camel_words) >= 2:
                for i in range(len(camel_words) - 1):
                    pair = f"{camel_words[i].lower()} {camel_words[i+1].lower()}"
                    keyword_map[pair].add(node_name)
                # Add full phrase for 3+ word compounds
                if len(camel_words) >= 3:
                    full_phrase = ' '.join(w.lower() for w in camel_words)
                    keyword_map[full_phrase].add(node_name)
            
            # Add synonyms
            synonyms = self.get_synonyms(node_name)
            for synonym in synonyms:
                keyword_map[synonym.lower()].add(node_name)
        
        for rel in self.schema.relationships:
            rel_type = rel['relationship'].lower()
            rel_key = f"{rel['source']}-{rel['relationship']}-{rel['target']}"
            keyword_map[rel_type].add(rel_key)
            
            # Also split relationship types on underscore
            rel_words = rel_type.replace('_', ' ').split()
            for word in rel_words:
                if len(word) > 2:
                    keyword_map[word].add(rel_key)
            
            if 'properties' in rel and rel['properties']:
                for prop in rel['properties']:
                    keyword_map[prop.lower()].add(rel_key)
        
        return dict(keyword_map)
    
    def extract_nodes_from_match(self, element: str) -> List[str]:
        """Extract node labels from a match result.
        
        If element is a relationship key like 'Session-HAS_TRANSFER-Transfer',
        extract and return the source and target nodes: ['Session', 'Transfer']
        
        If element is already a node label, return it as-is: ['Session']
        """
        # Check if it's a relationship pattern (contains exactly 2 hyphens with rel type in middle)
        parts = element.split('-')
        if len(parts) == 3 and parts[1].isupper():
            # It's a relationship: source-REL_TYPE-target
            return [parts[0], parts[2]]
        else:
            # It's a node label
            return [element]
    
    def normalize_to_nodes(self, matches: Dict[str, float]) -> Dict[str, float]:
        """Convert all matches to node labels, aggregating scores for relationships."""
        node_matches = defaultdict(float)
        
        for element, score in matches.items():
            nodes = self.extract_nodes_from_match(element)
            for node in nodes:
                # Only include if it's a valid node in our schema
                if node in self.schema.nodes:
                    node_matches[node] += score
        
        return dict(node_matches)
    
    def get_synonyms(self, term: str) -> List[str]:
        """Define synonyms for common fraud detection terms"""
        synonym_map = {
            # Customer & Identity
            'Customer': ['client', 'user', 'account holder', 'person'],
            'Face': ['biometric', 'facial', 'selfie', 'liveness'],
            'Passport': ['travel document', 'id document', 'identity'],
            'DrivingLicense': ['license', 'drivers license', 'dl', 'driving permit'],
            
            # Accounts & Finance
            'Account': ['bank account', 'acct'],
            'Internal': ['internal account', 'own account', 'primary account'],
            'External': ['external account', 'third party account', 'beneficiary account'],
            'HighRiskJurisdiction': ['high risk', 'risky jurisdiction', 'sanctioned', 'suspicious country'],
            'Transaction': ['payment', 'transfer', 'txn', 'money movement'],
            'Movement': ['fund movement', 'money flow'],
            'Counterparty': ['beneficiary', 'payee', 'recipient', 'third party'],
            
            # Contact & Location
            'Address': ['residence', 'location', 'home address', 'mailing address'],
            'Email': ['email address', 'mail', 'e-mail'],
            'Phone': ['telephone', 'mobile', 'cell', 'phone number'],
            'Country': ['nation', 'jurisdiction', 'territory'],
            'Location': ['geo', 'geolocation', 'place', 'city'],
            
            # Session & Events
            'Session': ['login session', 'user session', 'browser session'],
            'Authentication': ['auth', 'login', 'sign in', 'verification'],
            'Device': ['mobile device', 'computer', 'phone device', 'browser'],
            'IP': ['ip address', 'network address', 'internet protocol'],
            'ISP': ['internet provider', 'network provider'],
            
            # Events
            'ChangePhone': ['phone change', 'update phone', 'new phone'],
            'ChangeEmail': ['email change', 'update email', 'new email'],
            'ChangeAddress': ['address change', 'move', 'relocation', 'new address'],
            'AddExternalAccount': ['add beneficiary', 'new payee', 'add account'],
            'Transfer': ['wire transfer', 'bank transfer', 'send money', 'outbound transfer'],
            'Event': ['activity', 'action', 'occurrence'],
        }
        return synonym_map.get(term, [])
    
    def match_query(self, query: str) -> Dict[str, float]:
        """Match query using string/regex patterns"""
        query_lower = query.lower()
        matches = defaultdict(float)
        
        # Exact keyword matching
        for keyword, elements in self.keyword_map.items():
            if keyword in query_lower:
                for element in elements:
                    matches[element] += 2.0
        
        # Pattern-based matching for fraud detection domain
        patterns = {
            # Account takeover patterns
            r'takeover|ato|compromise|hijack': ['Session', 'Authentication', 'ChangePhone', 'ChangeEmail', 'ChangeAddress'],
            r'change.*phone|phone.*change|new.*phone': ['ChangePhone', 'Phone'],
            r'change.*email|email.*change|new.*email': ['ChangeEmail', 'Email'],
            r'change.*address|address.*change|move|relocation': ['ChangeAddress', 'Address'],
            
            # Transaction & transfer patterns
            r'transfer|wire|send.*money|payment': ['Transfer', 'Transaction', 'Movement'],
            r'beneficiary|payee|recipient|external.*account': ['External', 'Counterparty', 'AddExternalAccount'],
            r'high.*risk|suspicious.*country|sanctioned|risky': ['HighRiskJurisdiction', 'Country'],
            
            # Identity & KYC patterns
            r'kyc|identity|verification|verified': ['Customer', 'Passport', 'DrivingLicense', 'Face'],
            r'biometric|facial|liveness|selfie': ['Face'],
            r'passport|travel.*document': ['Passport'],
            r'license|driving|dl': ['DrivingLicense'],
            
            # Session & device patterns
            r'session|login|sign.*in|auth': ['Session', 'Authentication', 'Device', 'IP'],
            r'device|mobile|browser|user.*agent': ['Device'],
            r'ip.*address|network|isp|internet': ['IP', 'ISP', 'Location'],
            r'geolocation|geo|city|country': ['Location', 'Country', 'Address'],
            
            # Fraud investigation patterns
            r'fraud|suspicious|anomal|unusual': ['Session', 'Transaction', 'HighRiskJurisdiction', 'Authentication'],
            r'velocity|rapid|quick.*succession|multiple.*changes': ['ChangePhone', 'ChangeEmail', 'ChangeAddress', 'Session'],
            r'money.*launder|aml|financial.*crime': ['Transaction', 'HighRiskJurisdiction', 'External', 'Counterparty'],
        }
        
        for pattern, elements in patterns.items():
            if re.search(pattern, query_lower):
                for element in elements:
                    matches[element] += 1.0
        
        # Normalize all matches to node labels only
        return self.normalize_to_nodes(dict(matches))


class VectorMatcher:
    """Approach 2: Vector embedding-based matching"""
    
    def __init__(self, schema_parser: SchemaParser, model_name: str = 'all-MiniLM-L6-v2'):
        self.schema = schema_parser
        self.model = SentenceTransformer(model_name)
        self.element_embeddings = {}
        self.element_descriptions = {}
        self.build_embeddings()
    
    def build_embeddings(self):
        """Pre-compute embeddings for all schema elements"""
        descriptions = []
        element_names = []
        
        for node_name, node in self.schema.nodes.items():
            desc = f"{node_name.replace('_', ' ')} node with properties: {', '.join(node.properties)}"
            descriptions.append(desc)
            element_names.append(node_name)
            self.element_descriptions[node_name] = desc
        
        for rel in self.schema.relationships:
            props_desc = ""
            if 'properties' in rel and rel['properties']:
                props_desc = f" with properties: {', '.join(rel['properties'])}"
            
            desc = f"{rel['source']} {rel['relationship'].lower()} {rel['target']}{props_desc}"
            rel_key = f"{rel['source']}-{rel['relationship']}-{rel['target']}"
            descriptions.append(desc)
            element_names.append(rel_key)
            self.element_descriptions[rel_key] = desc
        
        embeddings = self.model.encode(descriptions)
        
        for i, element_name in enumerate(element_names):
            self.element_embeddings[element_name] = embeddings[i]
    
    def extract_nodes_from_match(self, element: str) -> List[str]:
        """Extract node labels from a match result.
        
        If element is a relationship key like 'Session-HAS_TRANSFER-Transfer',
        extract and return the source and target nodes: ['Session', 'Transfer']
        
        If element is already a node label, return it as-is: ['Session']
        """
        parts = element.split('-')
        if len(parts) == 3 and parts[1].isupper():
            return [parts[0], parts[2]]
        else:
            return [element]
    
    def normalize_to_nodes(self, matches: Dict[str, float]) -> Dict[str, float]:
        """Convert all matches to node labels, aggregating scores for relationships."""
        node_matches = defaultdict(float)
        
        for element, score in matches.items():
            nodes = self.extract_nodes_from_match(element)
            for node in nodes:
                if node in self.schema.nodes:
                    node_matches[node] += score
        
        return dict(node_matches)
    
    def match_query(self, query: str, top_k: int = 20) -> Dict[str, float]:
        """Match query using vector similarity. Returns only node labels."""
        query_embedding = self.model.encode([query])
        
        similarities = {}
        for element_name, element_embedding in self.element_embeddings.items():
            similarity = cosine_similarity(query_embedding, [element_embedding])[0][0]
            similarities[element_name] = float(similarity)
        
        # Get top matches before normalization (need more since we'll dedupe)
        sorted_matches = sorted(similarities.items(), key=lambda x: x[1], reverse=True)
        top_matches = dict(sorted_matches[:top_k])
        
        # Normalize to nodes and return top results
        node_matches = self.normalize_to_nodes(top_matches)
        sorted_nodes = sorted(node_matches.items(), key=lambda x: x[1], reverse=True)
        return dict(sorted_nodes[:10])


class HybridMatcher:
    """Hybrid approach combining string and vector matching"""
    
    def __init__(self, schema_parser: SchemaParser):
        self.schema = schema_parser
        self.string_matcher = StringMatcher(schema_parser)
        self.vector_matcher = VectorMatcher(schema_parser)
    
    def match_query(self, query: str, threshold: float = 0.3) -> Dict[str, float]:
        """Hybrid matching - union of string and vector matches. Returns only node labels."""
        # Get matches from both approaches
        string_matches = self.string_matcher.match_query(query)
        vector_matches = self.vector_matcher.match_query(query)
        
        # Combine results - union of both match sets
        combined_matches = defaultdict(float)
        
        # Add string matches with weight
        for element, score in string_matches.items():
            combined_matches[element] += score * 1.5
        
        # Add ALL vector matches (not just above threshold for inclusion)
        # but weight them by their similarity score
        for element, score in vector_matches.items():
            if score > threshold:
                combined_matches[element] += score * 2.0  # Boost vector matches
        
        # Sort and return top results
        sorted_matches = sorted(combined_matches.items(), key=lambda x: x[1], reverse=True)
        return dict(sorted_matches[:10])


class MatchingTester:
    """Framework for testing different matching approaches"""
    
    def __init__(self, schema_text: str):
        self.schema_parser = SchemaParser(schema_text)
        self.string_matcher = StringMatcher(self.schema_parser)
        self.vector_matcher = VectorMatcher(self.schema_parser)
        self.hybrid_matcher = HybridMatcher(self.schema_parser)
    
    def create_test_queries(self) -> List[Dict[str, any]]:
        """Create test queries for fraud detection schema with expected results"""
        return [
            {
                'query': 'Find sessions where phone, email, and address were all changed before a transfer',
                'expected_elements': ['Session', 'ChangePhone', 'ChangeEmail', 'ChangeAddress', 'Transfer'],
                'description': 'Account takeover detection - full PII change sequence'
            },
            {
                'query': 'Show me customers who transferred money to high risk jurisdictions',
                'expected_elements': ['Customer', 'Transaction', 'Transfer', 'HighRiskJurisdiction'],
                'description': 'High-risk transfer identification'
            },
            {
                'query': 'Which devices and IPs were used in suspicious login sessions?',
                'expected_elements': ['Device', 'IP', 'Session', 'Authentication'],
                'description': 'Session forensics query'
            },
            {
                'query': 'Find all external accounts added from unusual locations',
                'expected_elements': ['AddExternalAccount', 'External', 'Location', 'IP', 'Country'],
                'description': 'Suspicious beneficiary addition'
            },
            {
                'query': 'Customers with failed biometric verification',
                'expected_elements': ['Customer', 'Face', 'Authentication'],
                'description': 'KYC/Identity verification query'
            },
            {
                'query': 'Trace money flow from internal accounts to counterparties',
                'expected_elements': ['Internal', 'Transaction', 'Movement', 'Counterparty', 'External'],
                'description': 'Transaction tracing query'
            },
            {
                'query': 'Sessions with rapid velocity of contact detail changes',
                'expected_elements': ['Session', 'ChangePhone', 'ChangeEmail', 'ChangeAddress', 'Event'],
                'description': 'Velocity-based fraud detection'
            },
            {
                'query': 'Find authentication events followed by wire transfers over 10000',
                'expected_elements': ['Authentication', 'Transfer', 'Transaction', 'Event'],
                'description': 'Auth-to-transfer pattern matching'
            },
            {
                'query': 'Identify accounts hosted in sanctioned countries',
                'expected_elements': ['Account', 'HighRiskJurisdiction', 'Country', 'External'],
                'description': 'Sanctions screening query'
            },
            {
                'query': 'Show passport and driving license verification status for customers',
                'expected_elements': ['Customer', 'Passport', 'DrivingLicense'],
                'description': 'KYC document verification query'
            },
            {
                'query': 'Find ISPs associated with fraudulent session activity',
                'expected_elements': ['ISP', 'IP', 'Session', 'Location'],
                'description': 'Network-based fraud investigation'
            },
            {
                'query': 'Customers who changed their address to a different country then added a new payee',
                'expected_elements': ['Customer', 'ChangeAddress', 'Address', 'Country', 'AddExternalAccount', 'Counterparty'],
                'description': 'Cross-border relocation with beneficiary addition'
            }
        ]
    
    def evaluate_matcher(self, matcher, test_queries: List[Dict]) -> Dict[str, any]:
        """Evaluate a matcher's performance"""
        results = {
            'total_queries': len(test_queries),
            'recall_scores': [],
            'jaccard_scores': [],
            'execution_times': [],
            'detailed_results': []
        }
        
        for test_case in test_queries:
            start_time = time.time()
            matches = matcher.match_query(test_case['query'])
            execution_time = time.time() - start_time
            
            top_matches = list(matches.keys())[:10] if matches else []
            
            expected_set = set(test_case['expected_elements'])
            matched_set = set(top_matches)
            
            # Recall: What percentage of expected elements were found?
            recall = len(expected_set & matched_set) / len(expected_set) if expected_set else 0
            
            # Jaccard Similarity: Intersection over Union
            intersection = len(expected_set & matched_set)
            union = len(expected_set | matched_set)
            jaccard = intersection / union if union > 0 else 0
            
            results['recall_scores'].append(recall)
            results['jaccard_scores'].append(jaccard)
            results['execution_times'].append(execution_time)
            
            results['detailed_results'].append({
                'query': test_case['query'],
                'expected': test_case['expected_elements'],
                'matched': top_matches,
                'recall': recall,
                'jaccard': jaccard,
                'execution_time': execution_time
            })
        
        # Calculate averages
        results['avg_recall'] = np.mean(results['recall_scores'])
        results['avg_jaccard'] = np.mean(results['jaccard_scores'])
        results['avg_execution_time'] = np.mean(results['execution_times'])
        
        return results
    
    def run_comparison(self):
        """Run comprehensive comparison of all approaches"""
        test_queries = self.create_test_queries()
        
        print("Running Schema Matching Evaluation for Fraud Detection...\n")
        
        print("Testing String Matcher...")
        string_results = self.evaluate_matcher(self.string_matcher, test_queries)
        
        print("Testing Vector Matcher...")
        vector_results = self.evaluate_matcher(self.vector_matcher, test_queries)
        
        print("Testing Hybrid Matcher...")
        hybrid_results = self.evaluate_matcher(self.hybrid_matcher, test_queries)
        
        self.print_comparison(string_results, vector_results, hybrid_results)
        
        return {
            'string': string_results,
            'vector': vector_results,
            'hybrid': hybrid_results
        }
    
    def print_comparison(self, string_results, vector_results, hybrid_results):
        """Print formatted comparison results"""
        print("\n" + "="*80)
        print("FRAUD DETECTION SCHEMA MATCHING COMPARISON RESULTS")
        print("="*80)
        
        approaches = [
            ("String Matching", string_results),
            ("Vector Matching", vector_results),
            ("Hybrid Matching", hybrid_results)
        ]
        
        print(f"\n{'Approach':<20} {'Recall':<12} {'Jaccard':<12} {'Avg Time (ms)':<15}")
        print("-" * 60)
        
        for name, results in approaches:
            print(f"{name:<20} {results['avg_recall']:<12.3f} {results['avg_jaccard']:<12.3f} {results['avg_execution_time']*1000:<15.2f}")
        
        print("\n" + "="*80)
        print("METRIC DEFINITIONS")
        print("="*80)
        print("Recall:  % of expected elements found (higher = found more expected items)")
        print("Jaccard: Intersection/Union similarity (higher = closer match to expected set)")
        
        print("\n" + "="*80)
        print("DETAILED RESULTS BY QUERY")
        print("="*80)
        
        for i, test_case in enumerate(self.create_test_queries()):
            print(f"\nQuery {i+1}: {test_case['query']}")
            print(f"  Description: {test_case['description']}")
            print(f"  Expected: {test_case['expected_elements']}")
            
            for name, results in approaches:
                matched = results['detailed_results'][i]['matched'][:7]
                recall = results['detailed_results'][i]['recall']
                jaccard = results['detailed_results'][i]['jaccard']
                print(f"  {name:<18} Recall:{recall:.0%}  Jaccard:{jaccard:.2f}  Matched: {matched}")


def main():
    # Fraud Detection Schema
    schema_text = """
Node properties:
Account {suspendedDate: STRING, openDate: STRING, accountNumber: STRING, closedDate: STRING, accountType: STRING}
Transaction {date: STRING, amount: INTEGER, currency: STRING, type: STRING, message: STRING, transactionId: STRING}
Country {name: STRING, code: STRING}
Email {createdAt: STRING, address: STRING, domain: STRING}
Address {createdAt: STRING, latitude: FLOAT, addressLine1: STRING, addressLine2: STRING, postCode: STRING, region: STRING, postTown: STRING, longitude: FLOAT}
Customer {firstName: STRING, lastName: STRING, placeOfBirth: STRING, countryOfBirth: STRING, customerId: STRING, middleName: STRING, dateOfBirth: STRING}
DrivingLicense {expiryDate: STRING, createdAt: STRING, licenseNumber: STRING, issueDate: STRING, issuingCountry: STRING}
Face {createdAt: STRING, faceId: STRING, embedding: STRING}
Passport {expiryDate: STRING, passportNumber: STRING, createdAt: STRING, nationality: STRING, issuingCountry: STRING, issueDate: STRING}
Internal {suspendedDate: STRING, openDate: STRING, accountNumber: STRING, closedDate: STRING, accountType: STRING}
Phone {createdAt: STRING, number: STRING, countryCode: STRING}
ChangePhone {eventId: STRING}
Event {createdAt: STRING, eventId: STRING, method: STRING, status: STRING}
ChangeEmail {eventId: STRING}
HighRiskJurisdiction {suspendedDate: STRING, openDate: STRING, accountNumber: STRING, closedDate: STRING, accountType: STRING}
Device {deviceType: STRING, createdAt: STRING, userAgent: STRING, deviceId: STRING}
IP {ipAddress: STRING, createdAt: STRING}
Location {createdAt: STRING, country: STRING, city: STRING, latitude: FLOAT, postCode: STRING, longitude: FLOAT}
ISP {name: STRING, createdAt: STRING}
External {suspendedDate: STRING, openDate: STRING, accountNumber: STRING, closedDate: STRING, accountType: STRING}
Movement {date: STRING, createdAt: STRING, sequenceNumber: INTEGER, amount: INTEGER, authorisedBy: STRING, description: STRING, currency: STRING, validatedBy: STRING, movementId: STRING, status: STRING}
Transfer {eventId: STRING}
Counterparty {name: STRING, createdAt: STRING, counterpartyId: STRING, type: STRING, registrationNumber: STRING}
ChangeAddress {eventId: STRING}
AddExternalAccount {eventId: STRING}
Authentication {createdAt: STRING, eventId: STRING, method: STRING, status: STRING}
Session {createdAt: STRING, sessionId: STRING, status: STRING}
Relationship properties:
LOCATED_IN {createdAt: STRING}
HAS_DRIVING_LICENSE {verificationMethod: STRING, verificationStatus: STRING, verificationDate: STRING}
HAS_ADDRESS {lastChangedAt: STRING, addedAt: STRING, isCurrent: STRING, since: STRING}
HAS_FACE {verificationMethod: STRING, verificationStatus: STRING, verificationDate: STRING}
HAS_EMAIL {since: STRING}
HAS_PASSPORT {verificationMethod: STRING, verificationStatus: STRING, verificationDate: STRING}
HAS_ACCOUNT {since: STRING, role: STRING}
HAS_PHONE {since: STRING}
USED_BY {lastUsed: STRING}
IS_ALLOCATED_TO {createdAt: STRING}
IMPLIED {totalMovements: INTEGER}
The relationships:
(:Account)-[:PERFORMS]->(:Transaction)
(:Account)-[:IS_HOSTED]->(:Country)
(:Address)-[:LOCATED_IN]->(:Country)
(:Customer)-[:HAS_DRIVING_LICENSE]->(:DrivingLicense)
(:Customer)-[:HAS_ADDRESS]->(:Address)
(:Customer)-[:HAS_FACE]->(:Face)
(:Customer)-[:HAS_EMAIL]->(:Email)
(:Customer)-[:HAS_NATIONALITY]->(:Country)
(:Customer)-[:HAS_PASSPORT]->(:Passport)
(:Customer)-[:HAS_ACCOUNT]->(:Account)
(:Customer)-[:HAS_ACCOUNT]->(:Internal)
(:Customer)-[:HAS_PHONE]->(:Phone)
(:Internal)-[:PERFORMS]->(:Transaction)
(:Internal)-[:IS_HOSTED]->(:Country)
(:ChangePhone)-[:NEW_ADDRESS]->(:Phone)
(:ChangePhone)-[:OLD_ADDRESS]->(:Phone)
(:ChangePhone)-[:NEXT]->(:Event)
(:ChangePhone)-[:NEXT]->(:ChangeEmail)
(:HighRiskJurisdiction)-[:IS_HOSTED]->(:Country)
(:Device)-[:USED_BY]->(:Customer)
(:IP)-[:LOCATED_IN]->(:Location)
(:IP)-[:IS_ALLOCATED_TO]->(:ISP)
(:Transaction)-[:BENEFITS_TO]->(:HighRiskJurisdiction)
(:Transaction)-[:BENEFITS_TO]->(:Account)
(:Transaction)-[:BENEFITS_TO]->(:External)
(:Transaction)-[:IMPLIED]->(:Movement)
(:External)-[:IS_HOSTED]->(:Country)
(:Transfer)-[:HAS_TRANSACTION]->(:Transaction)
(:Counterparty)-[:HAS_ADDRESS]->(:Address)
(:Counterparty)-[:HAS_ACCOUNT]->(:Account)
(:Counterparty)-[:HAS_ACCOUNT]->(:External)
(:Counterparty)-[:HAS_ACCOUNT]->(:HighRiskJurisdiction)
(:ChangeAddress)-[:NEW_ADDRESS]->(:Address)
(:ChangeAddress)-[:OLD_ADDRESS]->(:Address)
(:ChangeAddress)-[:NEXT]->(:AddExternalAccount)
(:ChangeAddress)-[:NEXT]->(:Event)
(:AddExternalAccount)-[:ADD_ACCOUNT]->(:HighRiskJurisdiction)
(:AddExternalAccount)-[:ADD_ACCOUNT]->(:Account)
(:AddExternalAccount)-[:ADD_ACCOUNT]->(:External)
(:AddExternalAccount)-[:NEXT]->(:Event)
(:AddExternalAccount)-[:NEXT]->(:Transfer)
(:Authentication)-[:NEXT]->(:ChangePhone)
(:Authentication)-[:NEXT]->(:Event)
(:ChangeEmail)-[:NEW_ADDRESS]->(:Email)
(:ChangeEmail)-[:OLD_ADDRESS]->(:Email)
(:ChangeEmail)-[:NEXT]->(:ChangeAddress)
(:ChangeEmail)-[:NEXT]->(:Event)
(:Event)-[:ADD_ACCOUNT]->(:HighRiskJurisdiction)
(:Event)-[:ADD_ACCOUNT]->(:Account)
(:Event)-[:ADD_ACCOUNT]->(:External)
(:Event)-[:NEXT]->(:ChangePhone)
(:Event)-[:NEXT]->(:Event)
(:Event)-[:NEXT]->(:ChangeEmail)
(:Event)-[:NEXT]->(:ChangeAddress)
(:Event)-[:NEXT]->(:AddExternalAccount)
(:Event)-[:NEXT]->(:Transfer)
(:Event)-[:HAS_TRANSACTION]->(:Transaction)
(:Event)-[:NEW_ADDRESS]->(:Phone)
(:Event)-[:NEW_ADDRESS]->(:Email)
(:Event)-[:NEW_ADDRESS]->(:Address)
(:Event)-[:OLD_ADDRESS]->(:Phone)
(:Event)-[:OLD_ADDRESS]->(:Email)
(:Event)-[:OLD_ADDRESS]->(:Address)
(:Location)-[:LOCATED_IN]->(:Country)
(:Session)-[:HAS_AUTHENTICATION]->(:Authentication)
(:Session)-[:HAS_AUTHENTICATION]->(:Event)
(:Session)-[:HAS_CHANGE_EMAIL]->(:Event)
(:Session)-[:HAS_CHANGE_EMAIL]->(:ChangeEmail)
(:Session)-[:HAS_EVENT]->(:Authentication)
(:Session)-[:HAS_EVENT]->(:Event)
(:Session)-[:HAS_ADD_EXTERNAL_ACCOUNT]->(:AddExternalAccount)
(:Session)-[:HAS_ADD_EXTERNAL_ACCOUNT]->(:Event)
(:Session)-[:SESSION_USES_DEVICE]->(:Device)
(:Session)-[:HAS_CHANGE_ADDRESS]->(:ChangeAddress)
(:Session)-[:HAS_CHANGE_ADDRESS]->(:Event)
(:Session)-[:HAS_TRANSFER]->(:Event)
(:Session)-[:HAS_TRANSFER]->(:Transfer)
(:Session)-[:USES_IP]->(:IP)
(:Session)-[:HAS_CHANGE_PHONE]->(:ChangePhone)
(:Session)-[:HAS_CHANGE_PHONE]->(:Event)
"""
    
    # Run the comparison
    tester = MatchingTester(schema_text)
    results = tester.run_comparison()
    
    # Test the parser specifically
    print("\n" + "="*50)
    print("SCHEMA PARSING TEST")
    print("="*50)
    
    parser = SchemaParser(schema_text)
    
    print(f"\nParsed {len(parser.nodes)} nodes:")
    for name, node in list(parser.nodes.items())[:5]:
        print(f"  {name}: {node.properties[:4]}...")
    
    print(f"\nParsed {len(parser.relationships)} relationships:")
    for rel in parser.relationships[:5]:
        props = rel.get('properties', [])
        props_str = f" (props: {props})" if props else ""
        print(f"  {rel['source']} -[{rel['relationship']}]-> {rel['target']}{props_str}")


if __name__ == "__main__":
    main()