      *>--- conformance-case
      *> id: 2002-FMT-14_8_35_1
      *> rules: [2002-FMT-14.8.35.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.35.1 (SET statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TBL VALUE "ABCDE".
          05 ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       01 N PIC 9 VALUE 0.
       01 FLAG PIC X VALUE "N".
          88 FLAG-ON VALUE "Y".
       01  N-E PIC X.
       PROCEDURE DIVISION.
           SET IX TO 2
           SET IX UP BY 1
           DISPLAY ELT (IX)
           SET IX DOWN BY 2
           DISPLAY ELT (IX)
           SET N TO IX
           MOVE N TO N-E
           DISPLAY N-E
           SET FLAG-ON TO TRUE
           DISPLAY FLAG
           STOP RUN.
