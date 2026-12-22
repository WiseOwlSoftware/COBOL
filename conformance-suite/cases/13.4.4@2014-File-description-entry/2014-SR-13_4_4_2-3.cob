      *>--- conformance-case
      *> id: 2014-SR-13_4_4_2-3
      *> rules: [2014-SR-13.4.4.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:13.4.4.2 SR3 (File description entry). A refusal: the
      *> rule forbids line 17 of the program below, and WiseOwl refuses
      *> it at 2014 with COBOL7351 there; a compiler that accepts it
      *> fails. Placed from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Witness for 2014-SR-13.4.4.2-3 b): no record description entry,
      *> WRITE FILE without FROM; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NORECW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO "nr1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD TF RECORD CONTAINS 4 CHARACTERS.
       WORKING-STORAGE SECTION.
       01 W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       M.
           OPEN OUTPUT TF
           WRITE FILE TF
           CLOSE TF
           STOP RUN.
