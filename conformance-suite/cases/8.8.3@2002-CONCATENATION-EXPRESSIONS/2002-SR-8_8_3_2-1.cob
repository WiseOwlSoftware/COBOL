      *>--- conformance-case
      *> id: 2002-SR-8_8_3_2-1
      *> rules: [2002-SR-8.8.3.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.8.3.2 SR1 (Concatenation expressions). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CATTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(6) VALUE "AB" & "CD" & "EF".
       01 WS-B PIC X(4) VALUE "12" & "34".
       PROCEDURE DIVISION.
           DISPLAY "[" WS-A "]".
           DISPLAY "[" WS-B "]".
           STOP RUN.
