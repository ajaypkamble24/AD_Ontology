# Shopist AD-Ontology: quick demo

Matches the design doc "Shopist AD-Ontology: Helping Agents Change the Order Component".
Three layers (Business, Delivery, Agent runs), provenance as properties, the Jira issue as the hub.

There are two ways to see the same graph:

1. **All at once:** load `ad-demo-data.ttl & ad-demo-data2.ttl` (the final state).
2. **One agent run at a time:** run the SPARQL update files in `steps/` in order (one `INSERT DATA` per run,
   holding only that run's data) and watch each run add to the graph. When you finish, the graph is identical
   to option 1 (280 data triples).

## Pre-requisite 

Please make sure to install Graphwise/Ontotext graphDB (RDF) where ontology schema and data needs to be loaded.

## The story in the data

SHOP-482 "Add promo code to order placement" implements two requirement versions from Checkout BRD v2
(which replaced v1). Six agent runs take it from plan to production, nothing left waiting.

| Run | Agent | What it did |
| --- | --- | --- |
| 1 | A1 Planner | Found requirements and approved rules; impact is 4 components, top risk High |
| 2 | A2 Coder | PricingModule, CheckoutForm, ConfirmationEmail (approval 1 for the High-risk pricing edit); opened PR 77 |
| 3 | A2 Coder | OrderService and the OrderPlaced event (approval 2); pushed to PR 77 |
| 4 | A3 Tester | Wrote 3 change tests; ran them plus 2 regression tests: all passed |
| 5 | A4 Reviewer | Reviewed PR 77 against approved rules: approved |
| 6 | A5 Release | Merged, built Release 2.4.0, gates passed, deployed to staging then production, healthy |

Code components and tests now carry a repository path (`ad:codePath`):

| Component | Path |
| --- | --- |
| OrderService | `src/orders/order_service.py` |
| PricingModule | `src/pricing/calc_total.py` |
| CheckoutForm | `web/checkout/CheckoutForm.tsx` |
| ConfirmationEmail | `templates/email/order_confirmation.html` |

## Files

| File or folder | What it is |
| --- | --- |
| `ad-ontology.ttl` | Classes and links for the three layers, reusing OSLC and PROV-O |
| `ad-shapes.ttl` | SHACL rules: data quality, release gate, merge needs an approved review, policy check for agent runs |
| `ad-demo-data.ttl & ad-demo-data2.ttl` | The final state (happy path), unchanged apart from the new code paths |
| `steps/` | The same data as 7 SPARQL update files (baseline plus one per agent run). Each has an `INSERT DATA` with only that run's data; steps 1 and 6 also move forward the Jira and PR status with `DELETE DATA` plus `INSERT DATA` |
| `queries/q01..q10.rq` | The ten competency questions from the doc |
| `demo.py` | Final-state demo: SHACL findings plus the ten queries |
| `incremental_demo.py` | Step-by-step demo: reads, writes, run record, SHACL at every step, and a final identity check |


## The incremental steps

Load the ontology and shapes once (they are Turtle), then run the step files in order as SPARQL updates. This has to be performed in the GraphDB.
For each step:  run the step's `.ru` file, then run

| Step | Update file | Agent reads first | What it adds | Triples after |
| --- | --- | --- | --- | --- |
| 0 | `step00-baseline.ru` | nothing | Requirements and rules from Confluence; components with paths; SHOP-377 and its release; agents; SHOP-482 as "To Do", linked to its requirements, with no plan yet | 140 |
| 1 | `step01-planner.ru` | `a1_planner_reads_requirements.rq`, `a1_planner_reads_code.rq` | Run 1; the plan (SHOP-482 changes 4 components); status To Do becomes In Progress | 151 |
| 2 | `step02-coder-1.ru` | `a2_coder_reads.rq` | Approval 1, Run 2, commit a1b2c3, PR 77 (open) | 179 |
| 3 | `step03-coder-2.ru` | `a2_coder_reads.rq` | Approval 2, Run 3, commit d4e5f6; OrderService added to PR 77 | 198 |
| 4 | `step04-tester.ru` | `a3_tester_reads.rq` | 3 change tests, 5 test results, Run 4 | 240 |
| 5 | `step05-reviewer.ru` | `a4_reviewer_reads.rq` | Review of PR 77 (approved), Run 5 | 252 |
| 6 | `step06-release.ru` | `a5_release_reads.rq` | Release 2.4.0, staging and production deployments, Run 6; PR 77 merged; SHOP-482 Done | 280 |

What to notice:

- **A1 Planner** finds the 4 components from requirement, to concept, to code, before any plan exists
  (`inPlan` is false). After step 1 it is true.
- **A2 Coder** sees which components are High risk and need approval. Before step 3, `alreadyEdited` is true for
  three components and false for OrderService.
- **A3 Tester** sees ConfirmationEmail has no regression test (a gap), so it writes a change test for it.
- **A4 Reviewer** and **A5 Release** read a bundle of facts built by earlier runs. Without those runs the
  bundles would be empty, which is the point of writing every run back to the graph.
- Facts that move forward (Jira status, PR status) are changed with `DELETE DATA` plus `INSERT DATA` at the end of the
  step 1 and step 6 files. Everything else is a plain `INSERT DATA` holding only that run's data.
- Each run's file is what the agent would send to the graph store after it acts, so this is also a template for
  the real write-back.

### In GraphDB

1. Create a repository with no inference. Import `ad-ontology.ttl` and `ad-shapes.ttl` once.
2. Open the SPARQL tab, paste `steps/step00-baseline.ru`, and run it (GraphDB runs it as an update).
3. For each later step: paste the agent's reads query from `agents/` and run it, then paste the step's `.ru`
   file and run it. Steps 1 and 6 hold several operations separated by `;`, which GraphDB runs in one go.
4. After each step run `run_effects.rq` (change `ex:run-1` to the step's run) and `graph_growth.rq`.
5. After step 6 run `data_triple_count.rq`. It must return 280, the same as loading `ad-demo-data.ttl` alone.

Without the UI, send a step with curl instead:

```
curl -X POST -H "Content-Type: application/sparql-update" \
     --data-binary @steps/step02-coder-1.ru \
     http://localhost:7200/repositories/<repo>/statements
```

## Expected output (worked out by design)



**SHACL:** no findings at every step, and in the final state. With `--with-problems`, 4 violations:

| Focus | Message |
| --- | --- |
| Commit f9e8d7 | Commit must name the Jira issue it is for |
| Run 9 (blocked) | Run touches a High-risk component and has no approval |
| Deploy 2.3.8 to production | Production deployment includes a release with a failed test result |
| PR 99 | Pull request was merged without an approved review |

**Queries (issue SHOP-482, final state)**

| Q | Expected answer |
| --- | --- |
| Q1 | REQ-101 v2 and REQ-103 v2 (both approved), each with the approved rules: order total and discount cap. The extracted promo rule is left out |
| Q2 | SHOP-377 is on requirement v1, replaced by Checkout BRD v2; SHOP-482 is on approved v2 |
| Q3 | CheckoutForm (Medium), ConfirmationEmail (Low), OrderService (High) implement Order, each with its path |
| Q4 | PricingModule, OrderService, CheckoutForm, ConfirmationEmail with paths, all changed directly |
| Q5 | Change tests: valid promo, discount cap, email shows discount. Regression: checkout.e2e.spec, test_total_calculation |
| Q6 | Top risk rank 3: High risk, human approval needed |
| Q7 | Runs 1 to 6, all done |
| Q8 | Release 2.4.0 ready (5 results, 0 failed); Release 2.3.9 ready (1, 0); with problems loaded, Release 2.3.8 NOT ready |
| Q9 | No rows: no approved requirement without an issue, no issue without a test |
| Q10 | Requirements, SHOP-482, PR 77, Release 2.4.0, staging and production deployments, produced by Run 2 (A2 Coder); 4 rows |

## Notes

- Namespaces `https://example.com/shopist/...` are placeholders.
- Paths are relative to the repository root. Add the repository itself later if you have several.
- OSLC and PROV-O parent classes are reused by name; check them against the current specs before production use.
- Which components are High risk (here OrderService and PricingModule) is a team decision.
