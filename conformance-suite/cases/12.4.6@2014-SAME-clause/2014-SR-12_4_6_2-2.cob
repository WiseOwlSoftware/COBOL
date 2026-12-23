      *>--- conformance-case
      *> id: 2014-SR-12_4_6_2-2
      *> rules: [2014-SR-12.4.6.2-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:12.4.6.2 SR2 (SAME clause). A refusal: the rule forbids
      *> line 24 of the program below, and WiseOwl refuses it at 2014
      *> with COBOL2738 there; a compiler that accepts it fails. Placed
      *> from written and run by inventory-2014 r10 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Draft witness for 2014-SR-12.4.6.2-2: file-name-1 is a file of the containing program; refuse (2014).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2SR2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OF1 ASSIGN TO "D2SR2o.dat".
       DATA DIVISION.
       FILE SECTION.
       FD OF1 IS GLOBAL.
       01 O-REC PIC X(4).
       PROCEDURE DIVISION.
       M.
           CALL "D2SR2I".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D2SR2I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "D2SR2F1.dat".
           SELECT F2 ASSIGN TO "D2SR2F2.dat".
       I-O-CONTROL.
           SAME AREA FOR OF1 F1.
       DATA DIVISION.
       FILE SECTION.
       FD F1.
       01 F1-REC PIC X(4).
       FD F2.
       01 F2-REC PIC X(4).
       PROCEDURE DIVISION.
       I.
           DISPLAY "RAN".
       END PROGRAM D2SR2I.
       END PROGRAM D2SR2.
