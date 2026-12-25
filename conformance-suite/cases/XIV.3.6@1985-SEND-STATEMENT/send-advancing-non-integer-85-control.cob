      *>--- conformance-case
      *> id: send-advancing-non-integer-85-control
      *> rules: [1985-SR-XIV.3.6.3-3]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> Control of send-advancing-non-integer-85: identifier-3 is an
      *> integer data item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDADVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       01  N PIC 99 VALUE 1.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SEND OUT-CD FROM MSG WITH EMI AFTER N LINES
           END-IF
           DISPLAY "DONE".
           STOP RUN.
