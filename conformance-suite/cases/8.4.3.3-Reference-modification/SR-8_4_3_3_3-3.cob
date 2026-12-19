      *>--- conformance-case
      *> id: SR-8_4_3_3_3-3
      *> rules: [SR-8.4.3.3.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.3.3 SR3 (Reference-modification). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:8.4.3.3.3 SR3) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REFMOD2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(10) VALUE "ABCDEFGHIJ".
       01 WS-TAB.
          05 WS-ELEM PIC X(5) OCCURS 2 TIMES.
       PROCEDURE DIVISION.
           MOVE "ABCDE" TO WS-ELEM(1)
           MOVE "VWXYZ" TO WS-ELEM(2)
           DISPLAY WS-ELEM(2)(2:3)
           DISPLAY WS-TEXT(3:4)
           STOP RUN.
