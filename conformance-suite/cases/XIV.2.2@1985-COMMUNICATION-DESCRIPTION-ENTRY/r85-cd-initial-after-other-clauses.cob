      *>--- conformance-case
      *> id: r85-cd-initial-after-other-clauses
      *> rules: [1985-SR-XIV.2.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-cd-initial-after-other-clauses-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.2.2.3 SR3: "Except for the INITIAL clause, the
      *> optional clauses may be written in any order." The INITIAL
      *> clause follows another clause; its one place is before INPUT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CXF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K-A PIC X(5) VALUE "KEY01".
       01  K-N PIC 9(5) VALUE 12345.
       COMMUNICATION SECTION.
<<     CD  CIN FOR INPUT STATUS KEY IS I-ST INITIAL.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO DONE-P.
       NEVER-P.
           MOVE "A" TO K-A.
       DONE-P.
           DISPLAY "DONE".
           STOP RUN.
