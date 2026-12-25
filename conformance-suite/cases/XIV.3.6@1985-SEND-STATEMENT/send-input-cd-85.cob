      *>--- conformance-case
      *> id: send-input-cd-85
      *> rules: [1985-SR-XIV.3.6.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: send-input-cd-85-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.6.3 SR1. The communication description named by the
      *> marked SEND statement is for input.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDINCD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  IN-CD FOR INPUT.
       01  IN-REC PIC X(87).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND IN-CD FROM MSG WITH EMI
           END-IF
           DISPLAY "DONE".
           STOP RUN.
