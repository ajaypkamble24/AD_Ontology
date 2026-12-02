# STEP 6: RUN 6, A5 Release.
# Reads: review verdict, test results, High-risk approvals, PR status (the release gate).
# Writes: Release 2.4.0, staging and production deployments (healthy), and its run record.
# Also: PR 77 is merged and SHOP-482 is Done (the last four operations in this file).

PREFIX ad: <https://example.com/shopist/ad#>
PREFIX ex: <https://example.com/shopist/data#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>
PREFIX prov: <http://www.w3.org/ns/prov#>

INSERT DATA {
ex:rel-2.4.0 a ad:Release ; rdfs:label "Release 2.4.0" ;
    ad:validatedBy ex:res-1 , ex:res-2 , ex:res-3 , ex:res-4 , ex:res-5 .

ex:PR-77 ad:includedIn ex:rel-2.4.0 .

ex:deploy-staging-1 a ad:Deployment ; rdfs:label "Deploy 2.4.0 to staging" ;
    ad:deploys ex:rel-2.4.0 ; ad:toEnvironment ad:Staging ; ad:health "healthy" .
ex:deploy-prod-1 a ad:Deployment ; rdfs:label "Deploy 2.4.0 to production" ;
    ad:deploys ex:rel-2.4.0 ; ad:toEnvironment ad:Production ; ad:health "healthy" .

ex:run-6 a ad:AgentRun ; rdfs:label "Run 6" ;
    ad:performedBy ex:agent-release ; ad:worksOn ex:SHOP-482 ; ad:runStatus "done" ;
    ad:produced ex:rel-2.4.0 , ex:deploy-staging-1 , ex:deploy-prod-1 ;
    prov:generatedAtTime "2026-11-26T14:30:00Z"^^xsd:dateTime ;
    ad:summary "Merged PR 77, built Release 2.4.0, all gates passed; deployed to staging then production; health is good." .
} ;

# Release agent run: PR 77 is merged. Sync agent: Jira moves SHOP-482 to Done.
DELETE DATA { ex:PR-77 ad:prStatus "open" . } ;
INSERT DATA { ex:PR-77 ad:prStatus "merged" . } ;
DELETE DATA { ex:SHOP-482 ad:issueStatus "In Progress" . } ;
INSERT DATA { ex:SHOP-482 ad:issueStatus "Done" . }
