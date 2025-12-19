// create metagraph (data model+node labels+relationship types+property definitions) based off of apoc.meta.schema
//   change apoc.meta.schema 'sample' value as appropriate - smaller sample values run faster but may miss schema elements
CYPHER 25
MERGE (dataModel:__DataModel__ {name: 'TestModel'})
WITH dataModel
//CALL apoc.meta.schema() YIELD value
CALL apoc.meta.schema({sample: 1000}) YIELD value   // use sample to control how much graph is walked
UNWIND keys(value) as key
WITH dataModel, key, value[key] as value
WITH dataModel, key, value, value.type as type
CALL (*) {
    WHEN type = 'node' AND NOT key IN ['__NodeLabel__','__PropertyDefinition__','__RelationshipType__','__DataModel__'] THEN {
        // add node label
        MERGE (nl:__NodeLabel__ {label:key})
        MERGE (dataModel)-[:HAS_NODE_LABEL]->(nl)

        // add node properties
        UNWIND keys(value.properties) as propKey
        MERGE (pd:__PropertyDefinition__ {container: key, key: propKey})
        SET pd += value.properties[propKey]
        MERGE (nl)-[:HAS_PROPERTY]->(pd)
        WITH key, value, nl, collect(pd) as _

        UNWIND keys(value.relationships) as relKey
        WITH key, nl, relKey, value.relationships[relKey] as relValue
        WHERE relValue.direction = 'out' AND NOT relKey IN ['HAS_NODE_LABEL','HAS_RELATIONSHIP_TYPE','START_NODE_LABEL','END_NODE_LABEL','HAS_PROPERTY']
        CALL (dataModel, key, nl, relKey, relValue) {
            UNWIND relValue.labels as endLabel

            // add relationship type
            MERGE (rt:__RelationshipType__ {key: key + '_' + relKey + '_' + endLabel})        
            SET rt.type = relKey
            MERGE (dataModel)-[:HAS_RELATIONSHIP_TYPE]->(rt)

            // connect to start node label
            MERGE (startNodeLabel:__NodeLabel__ {label: key})
            MERGE (rt)-[:START_NODE_LABEL]->(startNodeLabel)

            // connect to end node label
            MERGE (endNodeLabel:__NodeLabel__ {label: endLabel})
            MERGE (rt)-[:END_NODE_LABEL]->(endNodeLabel)

            // add rel properties
            UNWIND keys(relValue.properties) as relPropKey
            MERGE (pd:__PropertyDefinition__ {container: key, key: relPropKey})
            SET pd += relValue.properties[relPropKey]
            MERGE (rt)-[:HAS_PROPERTY]->(pd)

            WITH rt, collect(endLabel) as _
            FINISH
        }
    }
}
FINISH;