      *>--- conformance-case
      *> id: receive-from-output-cd-85
      *> rules: [1985-SR-XIV.3.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: receive-input-cd-refusal-control-85
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.5.3 SR1: "Cd-name-1 must reference an input CD or
      *> input-output CD." COUT is an output CD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5RCV1.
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
<<             COUT MESSAGE INTO MSG.
       DONE-P.
           DISPLAY "OK".
           STOP RUN.
