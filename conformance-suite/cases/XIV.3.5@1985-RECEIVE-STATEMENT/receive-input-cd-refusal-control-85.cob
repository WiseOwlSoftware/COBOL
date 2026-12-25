      *>--- conformance-case
      *> id: receive-input-cd-refusal-control-85
      *> rules: [1985-SR-XIV.3.5.3-1]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> The legal twin of RECEIVE on an output CD (§1985:XIV.3.5.3
      *> SR1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5RCV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MSG PIC X(10).
       COMMUNICATION SECTION.
       CD CIN FOR INPUT SYMBOLIC QUEUE IS IN-Q STATUS KEY IS IST.
       CD COUT FOR OUTPUT STATUS KEY IS OS.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO DONE-P.
       NEVER-P.
           RECEIVE
               CIN MESSAGE INTO MSG.
       DONE-P.
           DISPLAY "OK".
           STOP RUN.
