      *>--- conformance-case
      *> id: 2014-SR-12_4_4_2-2
      *> rules: [2014-SR-12.4.4.2-2, 2002-SR-12.3.4.2-2, SR-12.4.5.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-12_4_4_2-2-control
      *> source-format: fixed
      *>---
      *> §2014:12.4.4.2 SR2 (File control entry). A refusal: the rule
      *> forbids line 13 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2634 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r9 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       CLASS-ID. S021K INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s021f.dat".
<<         SELECT F ASSIGN TO "s021f2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       PROCEDURE DIVISION.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT G ASSIGN TO "s021g.dat".
       DATA DIVISION.
       FILE SECTION.
       FD G.
       01 G-R PIC X(4).
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS S021K.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S021M2.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM S021M2.
