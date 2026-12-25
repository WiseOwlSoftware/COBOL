      *>--- conformance-case
      *> id: numeric-test-of-an-item-comp-by-its-group-85
      *> rules: [1985-SR-VI.6.3.1.2-p3]
      *> flag: {kind: syntax, at: [85]}
      *> control: numeric-test-of-an-item-comp-by-its-group-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.3.1.2: "Identifier-1 must reference a data item
      *> whose usage is explicitly or implicitly DISPLAY." "If the USAGE
      *> clause is written at a group level, it applies to each
      *> elementary item in the group" (§1985:VI.5.14.4 GR1), so the
      *> usage of CP is COMP. Fails if only a USAGE clause of the item's
      *> own entry is examined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NTCGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE COMP.
           05  CP PIC 999.
       PROCEDURE DIVISION.
       P1.
           MOVE 123 TO CP.
<<         IF CP IS NUMERIC DISPLAY "T" ELSE DISPLAY "F".
           STOP RUN.
