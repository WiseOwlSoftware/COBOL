      *>--- conformance-case
      *> id: 2014-SR-12_4_6_2-3
      *> rules: [2014-SR-12.4.6.2-3, 2002-SR-12.3.6.2-3,
      *>    SR-12.4.6.4.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_6_2-3-control
      *> source-format: fixed
      *>---
      *> §2014:12.4.6.2 SR3 (SAME clause). A refusal: the rule forbids
      *> line 11 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2738 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Witness for 2014-SR-12.4.6.2-3: file-name-2 of a SAME RECORD
      *> AREA clause is an external file; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMESR3B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "s3x1.dat".
           SELECT F2 ASSIGN TO "s3x2.dat".
       I-O-CONTROL.
<<         SAME RECORD AREA FOR F1 F2.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       FD F2 IS EXTERNAL.
       01 F2-REC PIC X(4).
       PROCEDURE DIVISION.
       M.
           DISPLAY "RAN".
           STOP RUN.
