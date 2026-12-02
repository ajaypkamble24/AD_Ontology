# STEP 2: RUN 2, A2 Coder (first coding step).
# Reads: the components to change, their code paths and risk.
# Writes: a human approval for the High-risk pricing edit, its run record, a commit, and PR 77 (still open).

PREFIX ad: <https://example.com/shopist/ad#>
PREFIX ex: <https://example.com/shopist/data#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>
PREFIX prov: <http://www.w3.org/ns/prov#>

INSERT DATA {
ex:approval-1 a ad:Approval ; ad:grantedBy ex:alice ; ad:approvalBasis "human" ;
    prov:generatedAtTime "2026-11-26T10:00:00Z"^^xsd:dateTime .

ex:run-2 a ad:AgentRun ; rdfs:label "Run 2" ;
    ad:performedBy ex:agent-coder ; ad:worksOn ex:SHOP-482 ; ad:runStatus "done" ;
    ad:touches ex:PricingModule , ex:CheckoutForm , ex:ConfirmationEmail ; ad:approvedBy ex:approval-1 ;
    ad:produced ex:commit-a1b2c3 , ex:PR-77 ;
    prov:generatedAtTime "2026-11-26T11:00:00Z"^^xsd:dateTime ;
    ad:summary "Applied the promo discount in pricing, checkout form and confirmation email; opened PR 77." .

ex:commit-a1b2c3 a ad:Commit ; rdfs:label "a1b2c3: promo in pricing, form and email" ;
    ad:isFor ex:SHOP-482 ; ad:partOf ex:PR-77 .

ex:PR-77 a ad:PullRequest ; rdfs:label "PR 77: promo code in order placement" ; ad:prStatus "open" ;
    ad:isFor ex:SHOP-482 ;
    ad:modifies ex:PricingModule , ex:CheckoutForm , ex:ConfirmationEmail .
}
