      *>--- conformance-case
      *> id: 2002-FMT-A_1_2_1
      *> rules: [2002-FMT-A.1.2.1]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.1 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDOUT.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS OUT-DCOUNT
           TEXT LENGTH IS OUT-TLEN
           STATUS KEY IS OUT-STATUS
           ERROR KEY IS OUT-ERRKEY
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABC" TO OUT-DEST
           IF OUT-DEST = "ABC"
               DISPLAY "DEST=ABC"
           ELSE
               DISPLAY "DEST=OTHER"
           END-IF
           STOP RUN.
