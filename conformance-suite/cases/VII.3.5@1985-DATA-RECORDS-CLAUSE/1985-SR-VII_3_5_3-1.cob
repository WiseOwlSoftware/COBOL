      *>--- conformance-case
      *> id: 1985-SR-VII_3_5_3-1
      *> rules: [1985-SR-VII.3.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VII_3_5_3-1-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.5.3 SR1: "Data-name-1 is the name of a data record
      *> and must have an 01 level-number record description, with the
      *> same name, associated with it." F1-FLD is an item of level 02.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85AHF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85AHF1.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 DATA RECORD IS F1-FLD.
       01  F1-REC.
           02  F1-FLD PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
