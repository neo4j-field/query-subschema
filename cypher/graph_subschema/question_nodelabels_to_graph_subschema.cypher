//  you may need to adjust the {0,5} in the ALL SHORTEST for larger models
//    if this causes performance issues, consider using the GDS Minimum Directed Steiner Tree algorithm

// replace these node labels with matching node labels for your question
WITH ['Customer', 'DrivingLicense', 'Passport', 'Authentication', 'Face'] as nodeLabels
WITH apoc.map.fromPairs([nl IN nodeLabels | [nl, apoc.coll.subtract(nodeLabels, [nl])]]) as map
UNWIND keys(map) as nl
WITH nl, map[nl] as value
CALL (nl, value) {
    MATCH p=ALL SHORTEST (n:__NodeLabel__ {label:nl}) 
        ((:!__DataModel__)--(:__RelationshipType__)--(:!__DataModel__)){0,5} 
        (end:__NodeLabel__ WHERE end.label IN value)
    RETURN p
}
RETURN p,
    [x IN nodes(p) |
        [(x)-[r:HAS_PROPERTY]->(prop) | [r,prop]]
    ]