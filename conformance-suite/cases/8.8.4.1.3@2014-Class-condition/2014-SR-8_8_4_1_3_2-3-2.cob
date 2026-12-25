      *>--- conformance-case
      *> id: 2014-SR-8_8_4_1_3_2-3-2
      *> rules: [2014-SR-8.8.4.1.3.2-3, SR-8.8.4.4.3-3,
      *>    2002-SR-8.8.4.1.3.2-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-8_8_4_1_3_2-3-2-control
      *>---
      *> §2014:8.8.4.1.3.2 SR3 (Class condition). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 2014 with COBOL2202 there; a compiler that accepts it fails.
      *> Placed from written and run by inventory-2014 r7 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR3-BOOLEAN-FUNCTION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(2) VALUE "01".
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF FUNCTION BOOLEAN-OF-INTEGER(1, 2) IS BOOLEAN
               DISPLAY "B T"
           ELSE
               DISPLAY "B F"
           END-IF
           STOP RUN.
