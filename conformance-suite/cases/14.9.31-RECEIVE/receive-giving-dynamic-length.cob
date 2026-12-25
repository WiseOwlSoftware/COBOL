      *>--- conformance-case
      *> id: receive-giving-dynamic-length
      *> rules: [SR-14.9.31.3-2]
      *> requires: [A.3-4, A.4.5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: receive-giving-dynamic-length-control
      *>---
      *> The leg of §2023:14.9.31.3 SR2: the DYNAMIC LENGTH clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       01 L PIC 9(4) VALUE 0.
       01 N PIC 9 VALUE 2.
       01 B PIC X DYNAMIC LENGTH LIMIT 20.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF L = 1
<<             RECEIVE FROM M GIVING B L
               END-RECEIVE
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
