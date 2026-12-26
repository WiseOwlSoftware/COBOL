      *>--- conformance-case
      *> id: send-without-indicator-input-cd-control
      *> rules: [2002-SR-A.2.6.2-1, 1985-SR-XIV.3.6.3-1]
      *> accept: [85, 2002]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The control of
      *> send-without-indicator-input-cd:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7SNDF1C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9 VALUE 1.
       01  MSG PIC X(8) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT SYMBOLIC QUEUE IS IN-Q STATUS KEY IS IN-ST.
       CD  COUT FOR OUTPUT STATUS KEY IS OUT-ST.
       PROCEDURE DIVISION.
       MAIN-P.
           IF W = 2
<<             SEND COUT FROM MSG
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
