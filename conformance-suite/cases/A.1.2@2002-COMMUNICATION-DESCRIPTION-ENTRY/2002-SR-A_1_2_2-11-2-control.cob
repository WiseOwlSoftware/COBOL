      *>--- conformance-case
      *> id: 2002-SR-A_1_2_2-11-2-control
      *> rules: [2002-SR-A.1.2.2-11]
      *> accept: [2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-A_1_2_2-11-2: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CDSUBC.
       DATA DIVISION.
       COMMUNICATION SECTION.
       CD OUT-CD FOR OUTPUT
           DESTINATION COUNT IS DEST-CNT
           ERROR KEY IS ERR-KEY
           SYMBOLIC DESTINATION IS SYM-DEST.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE "TERM1" TO SYM-DEST
           DISPLAY "OK"
           STOP RUN.
