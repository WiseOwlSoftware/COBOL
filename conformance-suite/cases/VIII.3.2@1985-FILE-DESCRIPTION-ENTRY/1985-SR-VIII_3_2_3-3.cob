      *>--- conformance-case
      *> id: 1985-SR-VIII_3_2_3-3
      *> rules: [1985-SR-VIII.3.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VIII_3_2_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:VIII.3.2.3 SR3: "One or more record description entries
      *> must follow the file description entry." No record description
      *> entry follows the entry of F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85BFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85BFF1.DAT"
               ORGANIZATION IS RELATIVE.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 RECORD CONTAINS 5 CHARACTERS.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
