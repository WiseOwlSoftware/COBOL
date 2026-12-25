      *>--- conformance-case
      *> id: 1985-SR-XIV_3_2_3-4
      *> rules: [1985-SR-XIV.3.2.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-XIV_3_2_3-4-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §1985:XIV.3.2.3 SR4: "Literal-1 or the content of the data
      *> item referenced by identifier-1 must be defined as
      *> alphanumeric." The literal is numeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85X1F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K-A PIC X(5) VALUE "KEY01".
       01  K-N PIC 9(5) VALUE 12345.
       COMMUNICATION SECTION.
       CD  COUT FOR OUTPUT
           DESTINATION COUNT IS O-CNT
           STATUS KEY IS O-ST
           ERROR KEY IS O-ERR
           SYMBOLIC DESTINATION IS O-DEST.
       PROCEDURE DIVISION.
       MAIN-P.
           GO TO DONE-P.
       NEVER-P.
<<         DISABLE OUTPUT COUT WITH KEY 123.
       DONE-P.
           DISPLAY "DONE".
           STOP RUN.
