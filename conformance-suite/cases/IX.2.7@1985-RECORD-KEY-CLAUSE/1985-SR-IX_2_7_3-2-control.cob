      *>--- conformance-case
      *> id: 1985-SR-IX_2_7_3-2-control
      *> rules: [1985-SR-IX.2.7.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IX.2.7.3 SR2: "Data-name-1 must reference a data item of
      *> the category alphanumeric within a record description entry
      *> associated with the file-name to which the RECORD KEY clause
      *> is subordinate." The program without the violation; the
      *> control of 1985-SR-IX_2_7_3-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85CTC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85CTC1.DAT"
               ORGANIZATION IS INDEXED
               RECORD KEY IS F1-A.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC.
           05  F1-K PIC X(3).
           05  F1-A PIC X(4).
           05  F1-N PIC 9(4).
           05  F1-S REDEFINES F1-N PIC X(2).
           05  F1-P REDEFINES F1-N PIC X(4).
           05  F1-E REDEFINES F1-N PIC XXBX.
       WORKING-STORAGE SECTION.
       01  W-K PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
