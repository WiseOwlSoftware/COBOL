      *>--- conformance-case
      *> id: send-advancing-non-integer-85
      *> rules: [1985-SR-XIV.3.6.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: send-advancing-non-integer-85-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.6.3 SR3. identifier-3 of the marked SEND statement
      *> is not an integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDADVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       01  N PIC 9V9 VALUE 1.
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
