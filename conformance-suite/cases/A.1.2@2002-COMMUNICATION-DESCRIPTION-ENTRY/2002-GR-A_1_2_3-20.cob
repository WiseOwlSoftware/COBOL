      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-20
      *> rules: [2002-GR-A.1.2.3-20]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR20 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. UNDECIDED: the confirmation pass asked whether the
      *> text decides the outcome: Without an MCS-defined set of known
      *> symbolic destinations, what observable outcome does a
      *> standalone program show when data-name-5 holds a name not known
      *> to the MCS or not formed as a system-name? Placed from the
      *> audit's draft, its confirmation UNDECIDED by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOUT5.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           TEXT LENGTH IS TXT-LEN
           STATUS KEY IS STAT-KEY
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 2 TO DEST-CNT
           MOVE "TERMA" TO SYM-DEST (1)
           MOVE "TERMB" TO SYM-DEST (2)
           DISPLAY "[" SYM-DEST (1) "]"
           DISPLAY "[" SYM-DEST (2) "]"
           DISPLAY DEST-CNT
           STOP RUN.
