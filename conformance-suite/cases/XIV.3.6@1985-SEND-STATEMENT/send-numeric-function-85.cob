      *>--- conformance-case
      *> id: send-numeric-function-85
      *> rules: [1985-SR-XIV.3.6.3-6]
      *> flag: {kind: syntax, at: [85]}
      *> control: send-numeric-function-85-control
      *> requires: [communication-facility-removed-2014, intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.6.3 SR6. identifier-1 of the marked SEND statement
      *> is a numeric function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDFUNC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND OUT-CD FROM FUNCTION LENGTH (MSG) WITH EMI
           END-IF
           DISPLAY "DONE".
           STOP RUN.
