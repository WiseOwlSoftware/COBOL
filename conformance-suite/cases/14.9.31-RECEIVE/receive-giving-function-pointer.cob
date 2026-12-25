      *>--- conformance-case
      *> id: receive-giving-function-pointer
      *> rules: [SR-14.9.31.3-2]
      *> requires: [A.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: receive-giving-function-pointer-control
      *>---
      *> The leg of §2023:14.9.31.3 SR2: a USAGE FUNCTION-POINTER
      *> clause in an item subordinate to identifier-1.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. RCVFNF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC 9(4).
       PROCEDURE DIVISION RETURNING R.
       MAIN-PARA.
           MOVE 1 TO R.
       END FUNCTION RCVFNF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVFPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION RCVFNF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       01 L PIC 9(4) VALUE 0.
       01 BT IS TYPEDEF STRONG.
          05 B1 PIC X(4).
          05 BA USAGE FUNCTION-POINTER TO RCVFNF.
       01 B TYPE BT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF L = 1
<<             RECEIVE FROM M GIVING B L
               END-RECEIVE
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
       END PROGRAM RCVFPT.
