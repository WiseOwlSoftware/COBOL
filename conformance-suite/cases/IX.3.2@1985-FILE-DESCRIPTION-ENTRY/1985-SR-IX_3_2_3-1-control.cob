      *>--- conformance-case
      *> id: 1985-SR-IX_3_2_3-1-control
      *> rules: [1985-SR-IX.3.2.3-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.3.2.3 SR1: "The level indicator FD identifies the
      *> beginning of a file description entry and must precede
      *> file-name-1." The program without the violation; the control
      *> of 1985-SR-IX_3_2_3-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CEC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CEC1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1-K.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(2).
           05  F1-V PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
