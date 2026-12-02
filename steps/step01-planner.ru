# STEP 1: RUN 1, A1 Planner.
# Reads: requirement versions, approved rules, the code behind the requirement concepts.
# Writes: its run record, and the list of components SHOP-482 will change (the plan).
# Also: the Sync agent moves the Jira status to In Progress (the last two operations in this file).

PREFIX ad: <https://example.com/shopist/ad#>
PREFIX ex: <https://example.com/shopist/data#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>
PREFIX prov: <http://www.w3.org/ns/prov#>

INSERT DATA {
ex:run-1 a ad:AgentRun ; rdfs:label "Run 1" ;
    ad:performedBy ex:agent-planner ; ad:worksOn ex:SHOP-482 ; ad:runStatus "done" ;
    prov:generatedAtTime "2026-11-26T09:30:00Z"^^xsd:dateTime ;
    ad:summary "Found requirement versions v2 and approved rules; impact is 4 components, top risk High; plan has two coding steps." .

ex:SHOP-482 ad:changes ex:PricingModule , ex:CheckoutForm , ex:OrderService , ex:ConfirmationEmail .
} ;

# Sync agent: Jira moves SHOP-482 from To Do to In Progress when the Planner starts.
DELETE DATA { ex:SHOP-482 ad:issueStatus "To Do" . } ;
INSERT DATA { ex:SHOP-482 ad:issueStatus "In Progress" . }
