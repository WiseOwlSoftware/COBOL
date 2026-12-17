      *>--- conformance-case
      *> id: 2002-GR-14_8_4_3-1
      *> rules: [2002-GR-14.8.4.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.4.3 GR1 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGA.
       PROCEDURE DIVISION.
           DISPLAY "A1"
           CALL "PROGB"
           DISPLAY "A2"
           STOP RUN.
       END PROGRAM PROGA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGB.
       PROCEDURE DIVISION.
           DISPLAY "B1"
           CALL "PROGC"
           DISPLAY "B2"
           GOBACK.
       END PROGRAM PROGB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PROGC.
       PROCEDURE DIVISION.
           DISPLAY "C1"
           GOBACK.
       END PROGRAM PROGC.
