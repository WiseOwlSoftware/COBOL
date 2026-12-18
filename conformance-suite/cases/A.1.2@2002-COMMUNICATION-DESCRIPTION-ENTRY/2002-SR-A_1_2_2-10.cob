      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-10
      *> rules: [2002-SR-A.1.2.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.2 SR10 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDUNIQ.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           TEXT LENGTH IS TXT-LEN
           STATUS KEY IS STAT-KEY
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO DEST-CNT
           MOVE 25 TO TXT-LEN
           MOVE "00" TO STAT-KEY
           MOVE "0" TO ERR-KEY
           MOVE "TERM1" TO SYM-DEST
           DISPLAY DEST-CNT
           DISPLAY TXT-LEN
           DISPLAY STAT-KEY
           DISPLAY ERR-KEY
           DISPLAY "[" SYM-DEST "]"
           STOP RUN.
