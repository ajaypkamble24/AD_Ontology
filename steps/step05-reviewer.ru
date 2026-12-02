# STEP 5: RUN 5, A4 Reviewer.
# Reads: PR 77, the files it changes, both commits, the approved rules, the test results.
# Writes: the review result (approved) and its run record.

PREFIX ad: <https://example.com/shopist/ad#>
PREFIX ex: <https://example.com/shopist/data#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>
PREFIX prov: <http://www.w3.org/ns/prov#>

INSERT DATA {
ex:review-77 a ad:ReviewResult ; rdfs:label "Review of PR 77" ; ad:reviews ex:PR-77 ; ad:verdict "approved" .

ex:run-5 a ad:AgentRun ; rdfs:label "Run 5" ;
    ad:performedBy ex:agent-reviewer ; ad:worksOn ex:SHOP-482 ; ad:runStatus "done" ;
    ad:produced ex:review-77 ;
    prov:generatedAtTime "2026-11-26T13:30:00Z"^^xsd:dateTime ;
    ad:summary "Reviewed PR 77 against approved rules and conventions: approved." .
}
