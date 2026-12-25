      *>--- conformance-case
      *> id: send-to-boolean-literal
      *> rules: [SR-14.9.38.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: send-to-boolean-literal-control
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> §2023:14.9.38.3 SR1. literal-1 of the marked SEND statement is
      *> a boolean literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDBOOLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND TO B"1" FROM REC RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
