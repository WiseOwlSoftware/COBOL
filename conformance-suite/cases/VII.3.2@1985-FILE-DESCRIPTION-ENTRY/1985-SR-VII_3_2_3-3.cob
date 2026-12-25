      *>--- conformance-case
      *> id: 1985-SR-VII_3_2_3-3
      *> rules: [1985-SR-VII.3.2.3-3, 1985-SR-IV.6.3.2.1-p2,
      *>    1985-FMT-IV.6.3.2.2.1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VII_3_2_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.2.3 SR3: "One or more record description entries
      *> must follow the file description entry." No record description
      *> entry follows the entry of F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85AFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85AFF1.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 RECORD CONTAINS 5 CHARACTERS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
