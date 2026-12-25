      *>--- conformance-case
      *> id: send-indicator-signed-85
      *> rules: [1985-SR-XIV.3.6.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: send-indicator-signed-85-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.6.3 SR2. identifier-2 of the marked SEND statement
      *> has an operational sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDINDS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       01  IND PIC S9 VALUE 3.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND OUT-CD FROM MSG WITH IND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
