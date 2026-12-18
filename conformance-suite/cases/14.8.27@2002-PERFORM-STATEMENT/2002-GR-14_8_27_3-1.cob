      *>--- conformance-case
      *> id: 2002-GR-14_8_27_3-1
      *> rules: [2002-GR-14.8.27.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.27.3 GR1 (PERFORM statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PVIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL.
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 START-VAL PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO TBL
           PERFORM VARYING IX FROM START-VAL BY 1 UNTIL IX > 3
               DISPLAY ELT (IX)
           END-PERFORM
           STOP RUN.
