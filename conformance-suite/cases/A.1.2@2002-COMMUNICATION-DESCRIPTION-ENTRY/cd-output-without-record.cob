      *>--- conformance-case
      *> id: cd-output-without-record
      *> rules: [2002-SR-A.1.2.2-8, 1985-SR-XIV.2.2.3-8]
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: cd-output-record-required-refusal-control
      *> requires: [communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> §2002:A.1.2.2 SR8: "If none of the optional clauses of the CD
      *> entry is specified, a level 01 data description entry shall
      *> follow the CD entry." The marked entry specifies none and none
      *> follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C4CDOT.
       DATA DIVISION.
       COMMUNICATION SECTION.
<<     CD COUT FOR OUTPUT.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK".
           STOP RUN.
