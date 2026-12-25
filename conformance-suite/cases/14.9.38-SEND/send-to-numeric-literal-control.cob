      *>--- conformance-case
      *> id: send-to-numeric-literal-control
      *> rules: [SR-14.9.38.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> Control of send-to-numeric-literal: literal-1 is an
      *> alphanumeric literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDNUMLT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MT USAGE MESSAGE-TAG.
       01  REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SEND TO "SRV1" FROM REC RETURNING MT
               END-SEND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
