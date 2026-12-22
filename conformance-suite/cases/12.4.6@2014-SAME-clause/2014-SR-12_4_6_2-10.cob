      *>--- conformance-case
      *> id: 2014-SR-12_4_6_2-10
      *> rules: [2014-SR-12.4.6.2-10]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.6.2 SR10 (SAME clause). A refusal: the rule forbids
      *> line 14 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2738 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Draft witness for 2014-SR-12.4.6.2-10: the second sort-merge area omits F1; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "DAF1.dat".
           SELECT F2 ASSIGN TO "DAF2.dat".
           SELECT S1 ASSIGN TO "DAS1.dat".
           SELECT S2 ASSIGN TO "DAS2.dat".
       I-O-CONTROL.
           SAME AREA FOR F1 F2
           SAME SORT AREA FOR S1 F1 F2
           SAME SORT-MERGE AREA FOR S2 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       FD F2.
       01 F2-REC PIC X(4).
       SD S1.
       01 S1-REC PIC X(4).
       SD S2.
       01 S2-REC PIC X(4).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
