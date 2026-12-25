      *>--- conformance-case
      *> id: 1985-SR-VII_3_9_3-2
      *> rules: [1985-SR-VII.3.9.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VII_3_9_3-2-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.9.3 SR2: "Data-name-1 must be in the
      *> Working-Storage Section." F1-ID is an item of the File
      *> Section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85ALF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85ALF1.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 VALUE OF SUITE-LABEL-ITEM-2 IS F1-ID.
       01  F1-REC.
           05  F1-ID PIC X(9).
       WORKING-STORAGE SECTION.
       01  W-ID PIC X(9) VALUE "FILE3".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
