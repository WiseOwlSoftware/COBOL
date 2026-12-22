      *>--- conformance-case
      *> id: 2014-SR-12_4_6_2-3-2
      *> rules: [2014-SR-12.4.6.2-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.6.2 SR3 (SAME clause). A refusal: the rule forbids
      *> line 11 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2738 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> 2014-SR-12.4.6.2-3: an external file in a SAME SORT AREA clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESR3C.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s3y1.dat".
           SELECT F2 ASSIGN TO "s3y2.dat".
           SELECT S1 ASSIGN TO "s3ys.dat".
       I-O-CONTROL.
           SAME SORT AREA FOR S1 F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       FD F2 IS EXTERNAL.
       01 F2-REC PIC X(4).
       SD S1.
       01 S1-REC PIC X(4).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
