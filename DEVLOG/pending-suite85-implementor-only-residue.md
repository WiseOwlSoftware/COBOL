## 101 COBOL-85 rows ruled implementor-only

After PB7142 and PB7175 the 85 suite owed 102 rows. The residue adjudicator ruled 101 of them IMPLEMENTOR-ONLY (a program that
shows the effect depends on a choice the 1985 text leaves to the implementor, mostly the Communication module's message control
system and the debugging module's switch) and three refuter shards tried to write a portable witness for each and failed: 101
UPHELD, 0 overturned.

The refuter records are `conformance-suite/implementor-only-refutations/pb7178.jsonl` (the `witness` key the shards added is
dropped; the loader does not read it). `conformance-suite/implementor-only.json` gained 99 entries; `1985-GR-XIV.2.2.4-25` and
`-30` were already ruled. Each entry takes the refuter's citation and quote, which passed `cite.py --check` on all 101; the
adjudicator's pair differed on 50 rows, some of them a list of citations the entry's single `citation` cannot hold. The argument
joins the adjudicator's `why` and the refuter's `reason`.

`obligations.py` refuses a ruled row no test names: 98 of the 99 owed rows were named by an accepted test (many are the tests
PB7142 withdrew as not portable), which is their pin. `1985-GR-VII.4.7.4-14` had no test; `w85_pb7178_pin_sequential_boundary`
pins WiseOwl's documented choice (DOC-A.1-108: a sequential file's boundary is the host medium's capacity, with no record-count
limit below it): 5000 WRITEs each answer 00 and read back in order.

Suite status at 85: rows owed 102 to 3 (`1985-GR-VI.4.4.4-7`, `-8` and `1985-GR-XIV.2.2.4-18` stay owed; the adjudicator did not
rule them implementor-only), NIST owed 724 to 35 and awaiting 1 to 190 (units whose only unmet rows are now documented
non-support). `generate.py --check` GREEN, `coverage.py --edition 85 --check` CURRENT, the pin passes in-process.
