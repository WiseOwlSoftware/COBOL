      *>--- conformance-case
      *> id: pb4743-receive-length-not-integer-control
      *> rules: [SR-14.9.31.3-3]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb4743-receive-length-not-integer:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N7-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       01 WS-FRAC PIC 9V99 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           IF WS-LEN NOT = 0
           RECEIVE MT GIVING WS-MSG WS-LEN
           END-RECEIVE END-IF.
           DISPLAY "OK"
           STOP RUN.
