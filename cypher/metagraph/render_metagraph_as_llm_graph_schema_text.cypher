// render the LLM as text in Text2Cypher schema format
MATCH (dataModel:__DataModel__ {name: 'TestModel'})
MATCH (dataModel)-[:HAS_NODE_LABEL]->(nl:__NodeLabel__ WHERE NOT nl.label IN ['__DataModel__']) 
WITH dataModel, collect(nl) as nodeList
MATCH (dataModel)-[:HAS_RELATIONSHIP_TYPE]->(rt:__RelationshipType__) 
WITH nodeList, collect(rt) as relList
WITH 
    'Node properties:\n' +
    apoc.text.join([
        node IN nodeList |
        node.label + ' {' + apoc.text.join([(node)-[:HAS_PROPERTY]->(pd) | pd.key + ": " + pd.type],', ') + '}'
    ],'\n') 
    +
    '\nRelationship properties:\n' +
    apoc.text.join([
        rel IN relList WHERE exists { (rel)-[:HAS_PROPERTY]->(pd) } |
        rel.type + ' {' + apoc.text.join([(rel)-[:HAS_PROPERTY]->(pd) | pd.key + ": " + pd.type],', ') + '}'
    ],'\n') 
    +
    '\nThe relationships:\n' +
    apoc.text.join([
        rel IN relList |
            '(:' + head([(rel)-[:START_NODE_LABEL]->(start) | start.label]) + ')'
            + '-[:' + rel.type + ']->'
            + '(:' + head([(rel)-[:END_NODE_LABEL]->(end) | end.label]) + ')'
    ],'\n') as llmSchemaText
RETURN llmSchemaText;