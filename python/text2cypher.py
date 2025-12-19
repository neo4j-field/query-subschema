import os
from neo4j import GraphDatabase
from neo4j_graphrag.retrievers import Text2CypherRetriever
from neo4j_graphrag.llm import OpenAILLM
from dotenv import load_dotenv

process_dir = os.getcwd()
env_file = os.path.join(process_dir, ".env")

load_dotenv(dotenv_path=env_file, override=True)

# 1. Neo4j driver
URI = os.getenv("NEO4J_URI")
AUTH = (os.getenv("NEO4J_USER"), os.getenv("NEO4J_PASSWORD"))
DATABASE = os.getenv("NEO4J_DATABASE")

# Connect to Neo4j database
driver = GraphDatabase.driver(URI, auth=AUTH)

# Create LLM object
llm = OpenAILLM(model_name="gpt-4o")

# (Optional) Specify your own Neo4j schema
neo4j_schema = """
"Node properties:
DrivingLicense {expiryDate: STRING, createdAt: STRING, licenseNumber: STRING, issueDate: STRING, issuingCountry: STRING}
Customer {firstName: STRING, lastName: STRING, placeOfBirth: STRING, countryOfBirth: STRING, customerId: STRING, middleName: STRING, dateOfBirth: STRING}
Face {createdAt: STRING, faceId: STRING, embedding: STRING}
Passport {expiryDate: STRING, passportNumber: STRING, createdAt: STRING, nationality: STRING, issuingCountry: STRING, issueDate: STRING}
Device {deviceType: STRING, createdAt: STRING, userAgent: STRING, deviceId: STRING}
Session {createdAt: STRING, sessionId: STRING, status: STRING}
Authentication {createdAt: STRING, eventId: STRING, method: STRING, status: STRING}
Phone {createdAt: STRING, number: STRING, countryCode: STRING}
ChangePhone {eventId: STRING}
Account {suspendedDate: STRING, openDate: STRING, accountNumber: STRING, closedDate: STRING, accountType: STRING}
Event {createdAt: STRING, eventId: STRING, method: STRING, status: STRING}
Email {createdAt: STRING, address: STRING, domain: STRING}
Address {createdAt: STRING, latitude: FLOAT, addressLine1: STRING, addressLine2: STRING, postCode: STRING, region: STRING, postTown: STRING, longitude: FLOAT}

Relationship properties:
HAS_DRIVING_LICENSE {verificationMethod: STRING, verificationStatus: STRING, verificationDate: STRING}
HAS_FACE {verificationMethod: STRING, verificationStatus: STRING, verificationDate: STRING}
HAS_PASSPORT {verificationMethod: STRING, verificationStatus: STRING, verificationDate: STRING}
USED_BY {lastUsed: STRING}
HAS_PHONE {since: STRING}
HAS_ACCOUNT {since: STRING, role: STRING}
HAS_EMAIL {since: STRING}
HAS_ADDRESS {lastChangedAt: STRING, addedAt: STRING, isCurrent: STRING, since: STRING}

The relationships:
(:Customer)-[:HAS_DRIVING_LICENSE]->(:DrivingLicense)
(:Customer)-[:HAS_FACE]->(:Face)
(:Customer)-[:HAS_PASSPORT]->(:Passport)
(:Device)-[:USED_BY]->(:Customer)
(:Session)-[:SESSION_USES_DEVICE]->(:Device)
(:Session)-[:HAS_AUTHENTICATION]->(:Authentication)
(:Session)-[:HAS_EVENT]->(:Authentication)
(:Customer)-[:HAS_PHONE]->(:Phone)
(:ChangePhone)-[:NEW_ADDRESS]->(:Phone)
(:Authentication)-[:NEXT]->(:ChangePhone)
(:ChangePhone)-[:OLD_ADDRESS]->(:Phone)
(:Customer)-[:HAS_ACCOUNT]->(:Account)
(:Event)-[:ADD_ACCOUNT]->(:Account)
(:Authentication)-[:NEXT]->(:Event)
(:Event)-[:NEW_ADDRESS]->(:Phone)
(:Customer)-[:HAS_EMAIL]->(:Email)
(:Event)-[:NEW_ADDRESS]->(:Email)
(:Customer)-[:HAS_ADDRESS]->(:Address)
(:Event)-[:NEW_ADDRESS]->(:Address)
(:Event)-[:OLD_ADDRESS]->(:Phone)
(:Event)-[:OLD_ADDRESS]->(:Email)
(:Event)-[:OLD_ADDRESS]->(:Address)"
"""

# (Optional) Provide user input/query pairs for the LLM to use as examples
examples = [
    "USER INPUT: 'Which actors starred in the Matrix?' QUERY: MATCH (p:Person)-[:ACTED_IN]->(m:Movie) WHERE m.title = 'The Matrix' RETURN p.name"
]

# Initialize the retriever
retriever = Text2CypherRetriever(
    driver=driver,
    llm=llm,  # type: ignore
    neo4j_schema=neo4j_schema,
    examples=examples,
)

# Generate a Cypher query using the LLM, send it to the Neo4j database, and return the results
query_text = "Show passport and driving license verification status for customers"
print(retriever.search(query_text=query_text))