## PB7146 addendum (2026-12-13): two of the five rows are pinned; three still wait for a harness form

Both pins are new tests in the `wiseowl/` tree; their entries are now in `conformance-suite/implementor-only.json`.
- **1985-GR-VI.3.4.4-1:** `w85_pb7146_pin_date_compiled_listing` (`wiseowl/cases/VI.3.4@1985-DATE-COMPILED-PARAGRAPH/`,
  option `listing: on`). The program reads its own listing and checks DOC-A.1-117 and DESIGN-listing.md sections 5 and
  6.2:
  - exactly one `DATE-COMPILED.` row prints the compile instant, in WHEN-COMPILED's form;
  - that row's indicator area holds `E`;
  - the written comment-entry appears nowhere in the listing.

  A control run with the paragraph made into comments fails all three checks.
- **1985-GR-VI.6.24.4-3:** `w85_pb7146_pin_stop_run_purges_messages` (`wiseowl/cases/VI.6.24@1985-STOP-STATEMENT/`). It
  has a server run unit, `w85_pb7146_stop_run_server.cbl`, and the declared queue file `mcs.json`. The server partly
  receives a message, leaves a SEND portion with no EMI, and executes STOP RUN. The test then reads that the
  partly-received message is gone from Q1 and that the portion is purged from Q3 (docs/conformance/3.3, the message
  control system rows; DESIGN-communication-facility.md section 6). A control server that never ends keeps the count at
  1, and the test never finishes; the harness's run budget reports that as a hang, not a pass.

Still owed: 1985-GR-VII.4.7.4-14 (a full medium) and 1985-GR-XIV.2.2.4-25, -30 (the message control system's schedule).
