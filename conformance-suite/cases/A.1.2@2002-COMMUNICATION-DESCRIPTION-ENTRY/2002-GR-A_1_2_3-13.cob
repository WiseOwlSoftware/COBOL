      *>--- conformance-case
      *> id: 2002-GR-A_1_2_3-13
      *> rules: [2002-GR-A.1.2.3-13]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:A.1.2.3 GR13 (Communication description entry). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSTAT.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS WS-Q
           STATUS KEY IS WS-STAT
           MESSAGE COUNT IS WS-CNT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ZZ" TO WS-STAT
           MOVE "NOSUCHQ" TO WS-Q
           ACCEPT CD-IN MESSAGE COUNT
           IF WS-STAT NOT = "ZZ"
               DISPLAY "STATUS SET"
           ELSE
               DISPLAY "STATUS UNCHANGED"
           END-IF
           DISPLAY "DONE"
           STOP RUN.
