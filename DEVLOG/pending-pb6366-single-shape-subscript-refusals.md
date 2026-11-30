## One refusal case per bad index-name subscript shape (PB6366)

PB6292's one refusal golden held four bad shapes in one program with one COBOL1637 expectation, so it passed while any one
statement was refused. Re-probe: the compiler is right (`SubscriptBinder.ScreenIndexNameSubscriptShape` refuses every shape); only
the net was loose. The combined case is replaced by eight single-subscript programs, each expecting COBOL1637 at 2002, 2014 and 2023:
`IX * 2`, `J + IX`, `IX + J`, `IX ** 2` (the four of the old case) and the four the screen also refuses with no witness: `- IX`,
`((IX))`, `IX + 1 + 1`, `IX + 1.0`. The accepting case `pb6292_index_name_subscript_forms` is kept. `FMT-8.4.2.3.2`'s `test-ref` cites the
eight; no row closed. Spec: ISO 8.4.2.3.2 and 8.8.1.1 (cite.py OK).
Verdicts: `generate.py --check` GREEN (11330 tests); filtered conformance run `DisplayName~pb6366`: Passed 24, Failed 0 (8 cases x 3 editions);
`work.py check` OK; `semgrep/verify.py` PASS.

Train 20261130T023852Z went RED on the WITNESS LOSS audit: the first commit hand-edited FMT-8.4.2.3.2's test-ref and dropped the deleted combined case without a recorded retirement. The row now goes through a record_verdicts batch (retire-witnesses with the reason, eight new test-refs); `audit_witness_loss.py --check` reads 0 unexcused, 1 retired; the SpecTraceabilityInventory drift tests pass (22/22) and the pb6366/pb6292 conformance cases pass (25/25).
