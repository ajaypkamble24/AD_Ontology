# STEP 4: RUN 4, A3 Tester.
# Reads: regression tests that already cover the changed components, and which components have no coverage.
# Writes: three new change tests, five test results (new and existing tests), and its run record.

PREFIX ad: <https://example.com/shopist/ad#>
PREFIX ex: <https://example.com/shopist/data#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>
PREFIX prov: <http://www.w3.org/ns/prov#>

INSERT DATA {
ex:T-promo-valid a ad:ChangeTest ; rdfs:label "test_apply_valid_promo" ; ad:codePath "tests/pricing/test_promo.py" ; ad:belongsTo ex:SHOP-482 .
ex:T-discount-cap a ad:ChangeTest ; rdfs:label "test_discount_not_above_subtotal" ; ad:codePath "tests/pricing/test_discount_cap.py" ; ad:belongsTo ex:SHOP-482 .
ex:T-email-discount a ad:ChangeTest ; rdfs:label "test_email_shows_discount" ; ad:codePath "tests/email/test_discount_in_email.py" ; ad:belongsTo ex:SHOP-482 .

ex:res-1 a ad:TestResult ; ad:ofTest ex:T-promo-valid ;     ad:outcome "passed" .
ex:res-2 a ad:TestResult ; ad:ofTest ex:T-discount-cap ;    ad:outcome "passed" .
ex:res-3 a ad:TestResult ; ad:ofTest ex:T-email-discount ;  ad:outcome "passed" .
ex:res-4 a ad:TestResult ; ad:ofTest ex:T-checkout-e2e ;    ad:outcome "passed" .
ex:res-5 a ad:TestResult ; ad:ofTest ex:T-total-calc ;      ad:outcome "passed" .

ex:run-4 a ad:AgentRun ; rdfs:label "Run 4" ;
    ad:performedBy ex:agent-tester ; ad:worksOn ex:SHOP-482 ; ad:runStatus "done" ;
    ad:produced ex:T-promo-valid , ex:T-discount-cap , ex:T-email-discount ,
                ex:res-1 , ex:res-2 , ex:res-3 , ex:res-4 , ex:res-5 ;
    prov:generatedAtTime "2026-11-26T13:00:00Z"^^xsd:dateTime ;
    ad:summary "Wrote 3 change tests; ran them with 2 regression tests after both coding steps: all passed." .
}
