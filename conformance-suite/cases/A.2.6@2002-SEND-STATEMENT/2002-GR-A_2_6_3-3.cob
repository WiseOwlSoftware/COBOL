      *>--- conformance-case
      *> id: 2002-GR-A_2_6_3-3
      *> rules: [2002-GR-A.2.6.3-3]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.2.6.3 GR3 (SEND statement). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SENDLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  MSG PIC X(10) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC.
           02  DEST-COUNT PIC 9(4).
           02  TEXT-LEN   PIC 9(4).
           02  STAT-KEY   PIC XX.
           02  ERR-KEY    PIC X.
           02  SYM-DEST   PIC X(12).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO DEST-COUNT
           MOVE "TERM1" TO SYM-DEST
           MOVE 11 TO TEXT-LEN
           SEND OUT-CD FROM MSG WITH EMI
           IF STAT-KEY = "00"
               DISPLAY "TRANSFERRED"
           ELSE
               DISPLAY "ERROR NO DATA"
           END-IF
           STOP RUN.
