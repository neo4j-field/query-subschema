# Model files
[Cypher Workbench](https://neo4j.com/labs/cypher-workbench/) was used to combine the Transaction Graph Base Model and Fraud Event Sequence Extension into a single model.

Here are the links to the Transaction Graph:
* [Base Model](https://neo4j.com/developer/industry-use-cases/data-models/transaction-graph/transaction/transaction-base-model/)
* [Fraud Event Sequence Extension](https://neo4j.com/developer/industry-use-cases/data-models/transaction-graph/fraud-event-sequence/fraud-event-sequence-model/)

The two model files here:

1. transaction_model_extended_workbench_json.json
2. transaction_model_extended_workbench_llm_text.txt

Are (1) an export of the Cypher Workbench model in native JSON format, and (2) the Cypher Workbench LLM text version.

> Note: The Cypher Workbench LLM text version has a slightly different format than the LLM text format used to render the `metagraph` schema and `sub metagraph` as a subschema. Those formats are used in the Text2Cypher examples [here](https://neo4j.com/docs/neo4j-graphrag-python/current/user_guide_rag.html#text2cypher-retriever).