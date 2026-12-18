      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-3
      *> rules: [2002-SR-12.2.6.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:12.2.6.2 SR3 (SPECIAL-NAMES paragraph). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFACE1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET STD-ALPHA IS NATIVE
           DECIMAL-POINT IS COMMA.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       END METHOD M1.
       END INTERFACE IFACE1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM  PIC 9V99 VALUE 1.5.
       01 WS-EDIT PIC 9.99.
       PROCEDURE DIVISION.
           MOVE WS-NUM TO WS-EDIT
           DISPLAY "INTERFACE ACCEPTED"
           DISPLAY WS-EDIT
           STOP RUN.
       END PROGRAM MAINPROG.
