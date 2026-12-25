      *>--- conformance-case
      *> id: 1985-SR-VII_3_9_3-2-control
      *> rules: [1985-SR-VII.3.9.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.9.3 SR2: "Data-name-1 must be in the
      *> Working-Storage Section." The program without the violation;
      *> the control of 1985-SR-VII_3_9_3-2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ALC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85ALC1.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 VALUE OF SUITE-LABEL-ITEM-2 IS W-ID.
       01  F1-REC.
           05  F1-ID PIC X(9).
       WORKING-STORAGE SECTION.
       01  W-ID PIC X(9) VALUE "FILE3".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
