      *>--- conformance-case
      *> id: 2002-GR-14_5_6-2
      *> rules: [2002-GR-14.5.6-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 GR2 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from the
      *> confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CCLASS2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. X
           CHARACTER CLASSIFICATION IS SYSTEM-DEFAULT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LOW   PIC X(4) VALUE "ab9c".
       01 WS-UP    PIC X(4) VALUE "XY-Z".
       01 WS-LOWA  PIC X(3) VALUE "abc".
       01 WS-MIX   PIC X(3) VALUE "a1c".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY FUNCTION UPPER-CASE(WS-LOW)
           DISPLAY FUNCTION LOWER-CASE(WS-UP)
           IF WS-LOWA IS ALPHABETIC-LOWER
               DISPLAY "LOWER"
           ELSE
               DISPLAY "NOT LOWER"
           END-IF
           IF WS-MIX IS ALPHABETIC
               DISPLAY "ALPHA"
           ELSE
               DISPLAY "NOT ALPHA"
           END-IF
           STOP RUN.
