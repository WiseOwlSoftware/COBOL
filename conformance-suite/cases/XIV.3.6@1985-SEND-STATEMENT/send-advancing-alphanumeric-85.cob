      *>--- conformance-case
      *> id: send-advancing-alphanumeric-85
      *> rules: [1985-SR-XIV.3.6.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: send-advancing-non-integer-85-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.6.3 SR3: "Identifier-3 must reference an integer
      *> data item." Identifier-3 of the marked SEND statement is
      *> alphanumeric: it has no decimal places, and it is no integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDADVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       01  N PIC XX VALUE "01".
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND OUT-CD FROM MSG WITH EMI AFTER N LINES
           END-IF
           DISPLAY "DONE".
           STOP RUN.
