      *>--- conformance-case
      *> id: 1985-SR-IX_3_2_3-3
      *> rules: [1985-SR-IX.3.2.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-IX_3_2_3-3-control
      *> source-format: fixed
      *>---
      *> §1985:IX.3.2.3 SR3: "One or more record description entries
      *> must follow the file description entry." No record description
      *> entry follows the entry of F1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CFF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CFF1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 RECORD CONTAINS 5 CHARACTERS.
       WORKING-STORAGE SECTION.
       01  F1-K PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
