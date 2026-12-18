      *>--- conformance-case
      *> id: 2002-GR-A_1_1-p1
      *> rules: [2002-GR-A.1.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.1 p1 (Data division). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDTEST.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT.
       01 OUT-REC.
          05 OUT-DEST-COUNT  PIC 9(4).
          05 OUT-TEXT-LEN    PIC 9(4).
          05 OUT-STATUS      PIC XX.
          05 OUT-ERR-KEY     PIC X.
          05 OUT-SYM-DEST    PIC X(12).
       01 OUT-ALL            PIC X(23).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO OUT-DEST-COUNT
           MOVE 5 TO OUT-TEXT-LEN
           MOVE "HELLO" TO OUT-SYM-DEST
           DISPLAY OUT-DEST-COUNT
           DISPLAY OUT-SYM-DEST(1:5)
           DISPLAY OUT-ALL(1:8)
           STOP RUN.
