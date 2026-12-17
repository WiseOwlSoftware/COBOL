      *>--- conformance-case
      *> id: 2002-SR-8_4_2_3_2-5
      *> rules: [2002-SR-8.4.2.3.2-5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.2.3.2 SR5 (Reference-modification). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(10) VALUE "ABCDEFGHIJ".
       PROCEDURE DIVISION.
           DISPLAY WS-TEXT(3:4).
           MOVE "XY" TO WS-TEXT(1:2).
           DISPLAY WS-TEXT.
           STOP RUN.
