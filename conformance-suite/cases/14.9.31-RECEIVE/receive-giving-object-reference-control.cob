      *>--- conformance-case
      *> id: receive-giving-object-reference-control
      *> rules: [SR-14.9.31.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> requires: [A.3-4]
      *>---
      *> The control of
      *> receive-giving-object-reference:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVOBJ-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       01 L PIC 9(4) VALUE 0.
       01 N PIC 9 VALUE 2.
       01 BT IS TYPEDEF STRONG.
          05 B1 PIC X(4).
          05 BA PIC X(8).
       01 B TYPE BT.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF L = 1
               RECEIVE FROM M GIVING B L
               END-RECEIVE
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
