      *>--- conformance-case
      *> id: 2002-SR-7_1_3_2-2
      *> rules: [2002-SR-7.1.3.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.1.3.2 SR2 (REPLACE statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       REPLACE ==WS-X== BY ==WS-B==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REPL1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(5) VALUE "ALPHA".
       01 WS-B PIC X(5) VALUE "BRAVO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY WS-X.
           DISPLAY WS-A.
           STOP RUN.
