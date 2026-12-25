      *>--- conformance-case
      *> id: receive-giving-occurs-depending-outside
      *> rules: [SR-14.9.31.3-2]
      *> requires: [A.3-4]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: receive-giving-occurs-depending-outside-control
      *>---
      *> The leg of §2023:14.9.31.3 SR2: an OCCURS clause whose
      *> DEPENDING ON item is not within identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RCVODX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M USAGE MESSAGE-TAG.
       01 L PIC 9(4) VALUE 0.
       01 N PIC 9 VALUE 2.
       01 B.
          05 C PIC 9 VALUE 2.
          05 BA PIC X OCCURS 1 TO 3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF L = 1
<<             RECEIVE FROM M GIVING B L
               END-RECEIVE
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
