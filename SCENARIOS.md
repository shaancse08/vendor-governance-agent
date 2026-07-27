# Seed Data — Planted Test Scenarios

16 `BusinessPartners`, covering 6 standalone (control) vendors and 5 deliberate pairs.
Use this as the expected-result oracle when you test the matching engine.

| # | BPs | Scenario | Name | Address | Tax Number | IBAN | Expected outcome |
|---|-----|----------|------|---------|------------|------|-------------------|
| 1 | 1000001–1000006 | Clean / unique | — | — | — | — | No match for any of these six, against each other or anyone else |
| 2 | 1000007 / 1000008 | **Exact duplicate** | Identical | Identical | Identical | Identical | Highest possible score → auto-merge candidate |
| 3 | 1000009 / 1000010 | **Tough — name/legal-form variant** | "Krueger Industrietechnik GmbH" vs "Kruger Industrietechnik GmbH & Co. KG" | Identical | Identical | Identical | Name string differs, but tax number + IBAN agree → should still resolve as high-confidence duplicate. Good test of whether your algorithm over-weights raw name-string similarity vs. identity keys (tax/IBAN) |
| 4 | 1000011 / 1000012 | **Tough — fraud pattern** | Identical | Identical | Identical | **Different** (DE vs PL) | Everything matches except the bank account → must NOT auto-merge regardless of composite score; this is the case a governance gate exists for |
| 5 | 1000013 / 1000014 | **False-positive trap** | Different (Ostwald vs Terhoeven) | Same city, different street | **Different** | **Same** (shared factoring account) | Should NOT be flagged as a duplicate — tests whether IBAN alone is over-trusted as an identity signal |
| 6 | 1000015 / 1000016 | **Decoy near-miss** | Similar-sounding surname (Meyer vs Meier) | Different city | Different | Different | Should score low / not be flagged — guards against naive "similar name = duplicate" logic |

Notes:
- Scenarios 3 and 4 share the same tax number pattern (identical) but diverge on IBAN — that contrast is the point: tax-number match alone isn't enough to decide auto-merge vs. escalate, IBAN agreement/disagreement is what should separate them.
- Scenario 5 is the inverse of scenario 4: IBAN agreement without name/tax agreement should not be read as a duplicate signal on its own.
- None of `DuplicateCandidates`, `GovernanceLog`, or `JobRuns` are seeded — those are populated only by actually running the matching engine and the batch job, not planted as fake history.
