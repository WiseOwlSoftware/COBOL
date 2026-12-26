      *>--- conformance-case
      *> id: send-without-indicator-input-cd
      *> rules: [2002-SR-A.2.6.2-1, 1985-SR-XIV.3.6.3-1]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: send-without-indicator-input-cd-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.6.3 SR1: "Cd-name-1 must reference an output CD or
      *> input-output CD." (§2002:A.2.6.2 SR1 the same.) The marked SEND
      *> statement is of format 1, without an indicator, and names an
      *> input CD. Fails if the kind of the CD is checked only where the
      *> WITH phrase is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7SNDF1.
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
<<             SEND CIN FROM MSG
           END-IF.
           DISPLAY "DONE".
           STOP RUN.
