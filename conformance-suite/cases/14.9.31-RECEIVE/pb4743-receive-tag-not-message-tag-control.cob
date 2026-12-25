      *>--- conformance-case
      *> id: pb4743-receive-tag-not-message-tag-control
      *> rules: [SR-14.9.31.3-1]
      *> accept: {from: 2023}
      *> requires: [A.3-4]
      *> source-format: fixed
      *>---
      *> The control of
      *> pb4743-receive-tag-not-message-tag:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4743N6-C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MT      USAGE MESSAGE-TAG.
       01 WS-MSG  PIC X(8) VALUE "HELLO".
       01 WS-LEN  PIC 9(4) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           IF WS-LEN NOT = 0
           RECEIVE MT GIVING WS-MSG WS-LEN
           END-RECEIVE END-IF.
           DISPLAY "OK"
           STOP RUN.
