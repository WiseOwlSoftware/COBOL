      *>--- conformance-case
      *> id: receive-giving-pointer
      *> rules: [SR-14.9.31.3-2]
      *> requires: [A.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: receive-giving-pointer-control
      *>---
      *> The leg of §2023:14.9.31.3 SR2: a USAGE POINTER clause in an
      *> item subordinate to identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVPTR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       01 L PIC 9(4) VALUE 0.
       01 N PIC 9 VALUE 2.
       01 BT IS TYPEDEF STRONG.
          05 B1 PIC X(4).
          05 BA USAGE POINTER.
       01 B TYPE BT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF L = 1
<<             RECEIVE FROM M GIVING B L
               END-RECEIVE
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
