      *>--- conformance-case
      *> id: 2014-SR-13_4_5_2-3
      *> rules: [2014-SR-13.4.5.2-3, 2014-SR-9.1.16-p2,
      *>    2014-SR-9.1.17-p2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.5.2 SR3 (Sort-merge file description entry). A
      *> refusal: the rule forbids line 16 of the program below, and
      *> WiseOwl refuses it at 2014 with COBOL1692 there; a compiler
      *> that accepts it fails. Placed from written and run by
      *> inventory-2014 r10 by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
      *> Draft witness for 2014-SR-13.4.5.2-3: WRITE FILE names an SD file; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DWF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "DWFS1.dat".
       DATA DIVISION.
       FILE SECTION.
       SD S1.
       01 S1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       M.
           WRITE FILE S1 FROM W.
           STOP RUN.
