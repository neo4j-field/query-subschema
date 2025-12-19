//  you may need to adjust the {0,5} in the ALL SHORTEST for larger models
//    if this causes performance issues, consider using the GDS Minimum Directed Steiner Tree algorithm

// replace these node labels with matching node labels for your question
WITH ['Customer', 'DrivingLicense', 'Passport', 'Authentication', 'Face'] as nodeLabels
WITH apoc.map.fromPairs([nl IN nodeLabels | [nl, apoc.coll.subtract(nodeLabels, [nl])]]) as map
UNWIND keys(map) as nl
WITH nl, map[nl] as value
// RETURN nl, value
CALL (nl, value) {
    MATCH p=ALL SHORTEST (n:__NodeLabel__ {label:nl}) ((:!__DataModel__)--(:__RelationshipType__)--(:!__DataModel__)){0,5} (end:__NodeLabel__ WHERE end.label IN value)
    RETURN p
}
WITH apoc.coll.toSet(apoc.coll.flatten(collect([node IN nodes(p) WHERE node:__NodeLabel__ | node]))) as nodeList,
    apoc.coll.toSet(apoc.coll.flatten(collect([rel IN nodes(p) WHERE rel:__RelationshipType__ | rel]))) as relList

WITH 
    'Node properties:\n' +
    apoc.text.join([
        node IN nodeList |
        node.label + ' {' + apoc.text.join([(node)-[:HAS_PROPERTY]->(pd) | pd.key + ": " + pd.type],', ') + '}'
    ],'\n') 
    +
    '\n\nRelationship properties:\n' +
    apoc.text.join([
        rel IN relList WHERE exists { (rel)-[:HAS_PROPERTY]->(pd) } |
        rel.type + ' {' + apoc.text.join([(rel)-[:HAS_PROPERTY]->(pd) | pd.key + ": " + pd.type],', ') + '}'
    ],'\n') 
    +
    '\n\nThe relationships:\n' +
    apoc.text.join([
        rel IN relList |
            '(:' + head([(rel)-[:START_NODE_LABEL]->(start) | start.label]) + ')'
            + '-[:' + rel.type + ']->'
            + '(:' + head([(rel)-[:END_NODE_LABEL]->(end) | end.label]) + ')'
    ],'\n') as llmSchemaText
RETURN llmSchemaText;

