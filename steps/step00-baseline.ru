# STEP 0: BASELINE. What the knowledge graph already holds before any agent works on SHOP-482.
# Written by the knowledge builders: K2 Document agent (Confluence) and K1 Sync agent (Jira, GitHub, CI).

###########################################################################
# Business layer (K2 Document agent, from Confluence)
###########################################################################

PREFIX ad: <https://example.com/shopist/ad#>
PREFIX ex: <https://example.com/shopist/data#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>
PREFIX xsd: <http://www.w3.org/2001/XMLSchema#>
PREFIX prov: <http://www.w3.org/ns/prov#>

INSERT DATA {
ex:BRD-Checkout-v1 a ad:DocumentVersion ;
    rdfs:label "Checkout BRD v1" ;
    ad:sourceSystem "Confluence" ; ad:status "replaced" ;
    prov:generatedAtTime "2026-08-01T09:00:00Z"^^xsd:dateTime ;
    ad:contains ex:REQ-101-v1 .

ex:BRD-Checkout-v2 a ad:DocumentVersion ;
    rdfs:label "Checkout BRD v2" ;
    ad:sourceSystem "Confluence" ; ad:status "approved" ;
    prov:generatedAtTime "2026-11-10T09:00:00Z"^^xsd:dateTime ;
    ad:replaces ex:BRD-Checkout-v1 ;
    ad:contains ex:REQ-101-v2 , ex:REQ-103-v2 ,
                ex:RULE-total , ex:RULE-discount-cap , ex:RULE-promo-single .

ex:REQ-101-v1 a ad:RequirementVersion ;
    rdfs:label "REQ-101 v1: customer can enter one promo code at checkout" ;
    ad:status "replaced" ; ad:sourceSystem "Confluence" ;
    ad:isAbout ad:Promo , ad:Order .

ex:REQ-101-v2 a ad:RequirementVersion ;
    rdfs:label "REQ-101 v2: customer can apply a promo code and see the discount before paying" ;
    ad:status "approved" ; ad:sourceSystem "Confluence" ;
    ad:isAbout ad:Promo , ad:Order .

ex:REQ-103-v2 a ad:RequirementVersion ;
    rdfs:label "REQ-103 v2: confirmation email shows the applied discount" ;
    ad:status "approved" ; ad:sourceSystem "Confluence" ;
    ad:isAbout ad:Order , ad:Discount .

ex:RULE-total a ad:BusinessRule ;
    rdfs:label "Rule: order total" ;
    ad:ruleText "Order total = line items + tax + shipping - discounts" ;
    ad:isAbout ad:Order ;
    ad:status "approved" ; ad:confidence 0.97 ; ad:sourceSystem "Confluence" .

ex:RULE-discount-cap a ad:BusinessRule ;
    rdfs:label "Rule: discount cap" ;
    ad:ruleText "A discount can never exceed the order subtotal" ;
    ad:isAbout ad:Discount , ad:Order ;
    ad:status "approved" ; ad:confidence 0.95 ; ad:sourceSystem "Confluence" .

# AI-extracted and not yet approved by a business analyst: agents must NOT rely on it
ex:RULE-promo-single a ad:BusinessRule ;
    rdfs:label "Rule: one promo per order" ;
    ad:ruleText "Only one promo code per order unless the promo is marked stackable" ;
    ad:isAbout ad:Promo ;
    ad:status "extracted" ; ad:confidence 0.71 ; ad:sourceSystem "Confluence" .

# Business concepts -> code (bridge)
ad:Order    ad:isImplementedBy ex:OrderService , ex:CheckoutForm , ex:ConfirmationEmail .
ad:Promo    ad:isImplementedBy ex:PricingModule .
ad:Discount ad:isImplementedBy ex:PricingModule , ex:ConfirmationEmail .

###########################################################################
# Delivery layer (K1 Sync agent, from Jira, GitHub, CI)
###########################################################################
ex:OrderService a ad:CodeComponent ; rdfs:label "OrderService" ;
    ad:codePath "src/orders/order_service.py" ;
    ad:riskLevel ad:High ; ad:dependsOn ex:PricingModule .
ex:PricingModule a ad:CodeComponent ; rdfs:label "PricingModule" ;
    ad:codePath "src/pricing/calc_total.py" ;
    ad:riskLevel ad:High .
ex:CheckoutForm a ad:CodeComponent ; rdfs:label "CheckoutForm" ;
    ad:codePath "web/checkout/CheckoutForm.tsx" ;
    ad:riskLevel ad:Medium ; ad:dependsOn ex:OrderService .
ex:ConfirmationEmail a ad:CodeComponent ; rdfs:label "ConfirmationEmail" ;
    ad:codePath "templates/email/order_confirmation.html" ;
    ad:riskLevel ad:Low ; ad:dependsOn ex:OrderService .

# Existing regression tests
ex:T-checkout-e2e a ad:RegressionTest ; rdfs:label "checkout.e2e.spec" ; ad:codePath "tests/e2e/checkout.e2e.spec.ts" ;
    ad:covers ex:CheckoutForm , ex:OrderService .
ex:T-total-calc a ad:RegressionTest ; rdfs:label "test_total_calculation" ; ad:codePath "tests/pricing/test_total_calc.py" ;
    ad:covers ex:PricingModule .

# Earlier, finished work: SHOP-377 is already in production
ex:SHOP-377 a ad:JiraIssue ; rdfs:label "SHOP-377 Add promo code field to checkout" ;
    ad:sourceSystem "Jira" ; ad:issueStatus "Done" ;
    ad:implements ex:REQ-101-v1 ; ad:changes ex:CheckoutForm .
ex:T-377-field a ad:ChangeTest ; rdfs:label "test_promo_field_visible" ; ad:codePath "web/checkout/CheckoutForm.test.tsx" ; ad:belongsTo ex:SHOP-377 .
ex:PR-70 a ad:PullRequest ; rdfs:label "PR 70: promo field" ; ad:prStatus "merged" ;
    ad:isFor ex:SHOP-377 ; ad:modifies ex:CheckoutForm ; ad:includedIn ex:rel-2.3.9 .
ex:review-70 a ad:ReviewResult ; rdfs:label "Review of PR 70" ; ad:reviews ex:PR-70 ; ad:verdict "approved" .
ex:rel-2.3.9 a ad:Release ; rdfs:label "Release 2.3.9" ; ad:validatedBy ex:res-9 .
ex:res-9 a ad:TestResult ; ad:ofTest ex:T-377-field ; ad:outcome "passed" .
ex:deploy-prod-old a ad:Deployment ; rdfs:label "Deploy 2.3.9 to production" ;
    ad:deploys ex:rel-2.3.9 ; ad:toEnvironment ad:Production ; ad:health "healthy" .

# The new Jira issue has just been created and linked to the approved requirements.
# Nothing else is known yet: no components to change, no agent has touched it.
ex:SHOP-482 a ad:JiraIssue ; rdfs:label "SHOP-482 Add promo code to order placement" ;
    ad:sourceSystem "Jira" ; ad:issueStatus "To Do" ;
    ad:implements ex:REQ-101-v2 , ex:REQ-103-v2 .

###########################################################################
# Agents and people (set up once)
###########################################################################
ex:agent-planner  a ad:Agent ; rdfs:label "A1 Planner" .
ex:agent-coder    a ad:Agent ; rdfs:label "A2 Coder" .
ex:agent-tester   a ad:Agent ; rdfs:label "A3 Tester" .
ex:agent-reviewer a ad:Agent ; rdfs:label "A4 Reviewer" .
ex:agent-release  a ad:Agent ; rdfs:label "A5 Release" .
ex:alice a prov:Person ; rdfs:label "Alice (tech lead)" .
}
