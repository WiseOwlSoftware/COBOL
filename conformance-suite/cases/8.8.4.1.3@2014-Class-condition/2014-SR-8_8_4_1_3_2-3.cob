      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-3
      *> rules: [2014-SR-8.8.4.1.3.2-3, SR-8.8.4.4.3-3,
      *>    2002-SR-8.8.4.1.3.2-3]
      *> requires: [A.3-15]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_8_4_1_3_2-3-control
      *>---
      *> §2014:8.8.4.1.3.2 SR3 (Class condition). A refusal: the rule
      *> forbids line 14 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2202 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D19A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS STANDARD-1
           CLASS LET IS "abc".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B PIC 9(4) USAGE BINARY VALUE 1.
       01  D PIC 9(4) VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF B IS AL
               DISPLAY "IN T"
           ELSE
               DISPLAY "IN F"
           END-IF
           GOBACK.
       END PROGRAM D19A.
