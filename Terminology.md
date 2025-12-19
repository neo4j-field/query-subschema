# Terminology
It is helpful to define terms to concisely describe what things are, how they can be referred to as a unit, how they are used, and where they are stored.

## Basic Terminology
To familiarize yourself with general Neo4j graph terminology please look here:

https://neo4j.com/docs/getting-started/appendix/graphdb-concepts/

The example defines:

Nodes with properties:
```
(tomHanks:Person {name: 'Tom Hanks'})
(forrestGump:Movie {title: 'Forrest Gump'})
```

A relationship with properties:
```
(tomHanks)-[:ACTED_IN {roles:['Forrest']}]->(forrestGump)
```

## Graph Data Model 
A graph data model consists of all of the following:

* Node Labels: `Person`, `Movie`
* Node Property Keys: `Person.name`, `Movie.title`
* Relationship Types: `ACTED_IN`
* Relationship Property Keys: `ACTED_IN.roles`

For our purposes we need to further refine a relationship type to start and end at specific node labels, so `ACTED_IN`, will become more specific:

```
(:Person)-[:ACTED_IN]->(:Movie)
```
Using this more specific form enables the structure of the graph to be accurately represented.

A Data Model or Graph Data Model typically starts as a design time artifact before data is loaded into the graph. Once a Neo4j database actually has been loaded with nodes and relationships, the structure - the labels for the nodes, relationships, and property keys can now be referred to as the `graph schema`.

### Question
The question to use as input into the `schema_matching.py` to select the most relevant node labels from the `graph schema`.

## Graph Schema
Due to standard industry terminology and it's usage in the Neo4j functions/procedures `apoc.meta.schema` and `db.schema.visualization` it is appropriate to use the term `graph schema` to represent the set of all node labels, relationship types, and property keys that defined the structure of the loaded graph data in the Neo4j database.

> We will be using `Graph Schema` or `graph schema` to refer to the structure of the graph. We will use the more specific view of a Relationship Type that includes it's start and end node labels as defined in Graph Data Model.

The graph schema is produced on demand when one of the above functions is called.

### Schema
A Schema defined [here]((https://neo4j.com/docs/getting-started/cypher/schema/)) and [here](https://neo4j.com/docs/getting-started/appendix/graphdb-concepts/#graphdb-schema) in the official Neo4j docs refers to the set of Indexes and Constraints that can be applied to node labels, proeprty keys, and relationship types. 

This is a more restrictive term and when we refer to a `graph schema` we will refer to any node label, relationship type, or property key that exists in the graph database, whether it has an associated Index or Constraint.

In this project if `schema` is used by itself, it is equivalent to using `graph schema`.

## Graph Subschema
`Graph subschema` will be the most relevant portion of the `graph schema` as it pertains to the `question`. 

Sometimes just the term `subschema` is used.

## Schema Matching (schema_matching.py)
This is a program that will take as input `question`(s) and the `LLM graph schema text` and produce a set of `node labels` that can be used to generate the `LLM graph subschema text`.

## Graph Schema Representations
The Graph Schema has two natural representations as produced by these functions:

* apoc.meta.schema: a JSON serialization of the node labels, relationship types, and property keys
* db.schema.visualization: a graph visualization of the graph schema

However, we need additional representations in order to manipulate and subset the graph schema, and to use it as input for Text2Cypher.

### LLM graph schema text
The GraphRAG for Python package defines a text format [here](https://neo4j.com/docs/neo4j-graphrag-python/current/user_guide_rag.html#text2cypher-retriever) that is friendly enough for an LLM to consume, so that the LLM can generate Cypher statements that conform to the graph schema.

The example is copied here:
```
neo4j_schema = """
Node properties:
Person {name: STRING, born: INTEGER}
Movie {tagline: STRING, title: STRING, released: INTEGER}
Relationship properties:
ACTED_IN {roles: LIST}
REVIEWED {summary: STRING, rating: INTEGER}
The relationships:
(:Person)-[:ACTED_IN]->(:Movie)
(:Person)-[:DIRECTED]->(:Movie)
(:Person)-[:PRODUCED]->(:Movie)
(:Person)-[:WROTE]->(:Movie)
(:Person)-[:FOLLOWS]->(:Person)
(:Person)-[:REVIEWED]->(:Movie)
"""
```

The `LLM graph schema text` is used as input in `schema_matching.py`.

### Meta-graph
We can represent things like Node Labels, Relationship Types, and Properties as nodes themselves. For instance:

Node Labels:
```
(person:__NodeLabel__ {label:'Person'})
(movie:__NodeLabel__ {label:'Movie'})
```

Node Properties:
```
(personName:__PropertyDefinition__ {container: 'Person', key: 'name'})
(person)-[:HAS_PROPERTY]->(personName)
```

Relationship Types:
```
(personActedInMovie:__RelationshipType__ {key: 'Person_ACTED_IN_Movie', type: 'ACTED_IN'})        
(personActedInMovie)-[:START_NODE_LABEL]->(pesron)
(personActedInMovie)-[:END_NODE_LABEL]->(movie)
```

When we represent the graph schema as nodes, relationships, and properties, and load that into a graph, we can refer to it as the `meta-graph`, as it represents the structural schema information about the actual graph. 

The `meta-graph` is stored in Neo4j as a graph.

### Meta-subgraph
When we query the meta-graph and select a relevant subset, we will refer to this as the `meta-subgraph`. 

It's the portion of the `meta-graph` that should be used to generate the `LLM graph subschema text`.

### LLM graph subschema text
This is the meta-subgraph, represented as LLM-friendy text. It contains the most relevant parts of the graph schema related to a question in a form the LLM can use.

This should be used as input into Text2Cypher calls requesting a `neo4j_schema`.







