      *>--- conformance-case
      *> id: 1985-GR-IV_6_4_2_1_1-6-control
      *> rules: [1985-GR-IV.6.4.2.1.1-6]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of 1985-GR-IV_6_4_2_1_1-6 and of
      *> receive-with-data-in-an-in-line-perform-85: with END-RECEIVE
      *> the statement with each phrase is a delimited scope statement,
      *> which is an imperative statement. RCV-PARA is not executed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVTSTC.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-MSG PIC X(80).
       COMMUNICATION SECTION.
       CD  CD-IN FOR INPUT.
       01  CD-IN-AREA PIC X(87).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "START".
           STOP RUN.
       RCV-PARA.
           PERFORM 1 TIMES
               RECEIVE CD-IN MESSAGE INTO WS-MSG NO DATA CONTINUE
               END-RECEIVE
               RECEIVE CD-IN MESSAGE INTO WS-MSG WITH DATA CONTINUE
               END-RECEIVE
           END-PERFORM.
