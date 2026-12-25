      *>--- conformance-case
      *> id: r85-cd-initial-after-other-clauses-control
      *> rules: [1985-SR-XIV.2.2.3-3]
      *> accept: [85]
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.3 SR3: "Except for the INITIAL clause, the
      *> optional clauses may be written in any order." The program
      *> without the violation; the control of
      *> r85-cd-initial-after-other-clauses.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CXC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K-A PIC X(5) VALUE "KEY01".
       01  K-N PIC 9(5) VALUE 12345.
       COMMUNICATION SECTION.
       CD  CIN FOR INITIAL INPUT STATUS KEY IS I-ST.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO DONE-P.
       NEVER-P.
           MOVE "A" TO K-A.
       DONE-P.
           DISPLAY "DONE".
           STOP RUN.
