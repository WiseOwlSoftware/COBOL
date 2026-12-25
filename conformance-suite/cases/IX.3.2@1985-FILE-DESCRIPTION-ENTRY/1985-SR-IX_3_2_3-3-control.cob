      *>--- conformance-case
      *> id: 1985-SR-IX_3_2_3-3-control
      *> rules: [1985-SR-IX.3.2.3-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.3.2.3 SR3: "One or more record description entries
      *> must follow the file description entry." The program without
      *> the violation; the control of 1985-SR-IX_3_2_3-3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CFC1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F1 RECORD CONTAINS 5 CHARACTERS.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
