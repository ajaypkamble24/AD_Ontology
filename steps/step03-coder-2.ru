# STEP 3: RUN 3, A2 Coder (second coding step, the other High-risk component).
# Reads: OrderService details and that it needs approval.
# Writes: a second approval, its run record, a second commit, and adds OrderService to PR 77.

PREFIX ad: <https://example.com/shopist/ad#>
PREFIX ex: <https://example.com/shopist/data#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>
PREFIX prov: <http://www.w3.org/ns/prov#>

INSERT DATA {
ex:approval-2 a ad:Approval ; ad:grantedBy ex:alice ; ad:approvalBasis "human" ;
    prov:generatedAtTime "2026-11-26T11:30:00Z"^^xsd:dateTime .

ex:run-3 a ad:AgentRun ; rdfs:label "Run 3" ;
    ad:performedBy ex:agent-coder ; ad:worksOn ex:SHOP-482 ; ad:runStatus "done" ;
    ad:touches ex:OrderService ; ad:approvedBy ex:approval-2 ;
    ad:produced ex:commit-d4e5f6 ;
    prov:generatedAtTime "2026-11-26T12:15:00Z"^^xsd:dateTime ;
    ad:summary "Added the discount to OrderService and the OrderPlaced event; pushed to PR 77." .

ex:commit-d4e5f6 a ad:Commit ; rdfs:label "d4e5f6: discount in OrderService and OrderPlaced event" ;
    ad:isFor ex:SHOP-482 ; ad:partOf ex:PR-77 .

ex:PR-77 ad:modifies ex:OrderService .
}
