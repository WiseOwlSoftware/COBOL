      *>--- conformance-case
      *> id: receive-giving-occurs-depending-outside-control
      *> rules: [SR-14.9.31.3-2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> requires: [A.3-4]
      *>---
      *> The control of
      *> receive-giving-occurs-depending-outside:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVODX-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       01 L PIC 9(4) VALUE 0.
       01 N PIC 9 VALUE 2.
       01 B.
          05 C PIC 9 VALUE 2.
          05 BA PIC X OCCURS 1 TO 3 TIMES DEPENDING ON C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF L = 1
               RECEIVE FROM M GIVING B L
               END-RECEIVE
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
