      *>--- conformance-case
      *> id: send-indicator-not-integer-85-control
      *> rules: [1985-SR-XIV.3.6.3-2]
      *> accept: [85]
      *> source-format: fixed
      *> requires: [communication-facility-removed-2014]
      *>---
      *> Control of send-indicator-not-integer-85: identifier-2 is a
      *> one-character integer.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNDINDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       01  IND PIC 9 VALUE 3.
       COMMUNICATION SECTION.
       CD  OUT-CD FOR OUTPUT.
       01  OUT-REC PIC X(23).
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
               SEND OUT-CD FROM MSG WITH IND
           END-IF
           DISPLAY "DONE".
           STOP RUN.
