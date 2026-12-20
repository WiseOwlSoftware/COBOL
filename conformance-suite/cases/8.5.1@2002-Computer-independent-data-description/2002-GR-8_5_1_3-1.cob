      *>--- conformance-case
      *> id: 2002-GR-8_5_1_3-1
      *> rules: [2002-GR-8.5.1.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.1.3 GR1 (Computer independent data description). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMBTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-LEN  PIC 9.
       01  W-LEN-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE W-LEN = FUNCTION LENGTH (NX"00650301")
           MOVE W-LEN TO W-LEN-E
           DISPLAY W-LEN-E
           STOP RUN.
