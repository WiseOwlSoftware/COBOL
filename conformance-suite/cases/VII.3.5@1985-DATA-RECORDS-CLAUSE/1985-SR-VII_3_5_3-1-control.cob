      *>--- conformance-case
      *> id: 1985-SR-VII_3_5_3-1-control
      *> rules: [1985-SR-VII.3.5.3-1, 1985-FMT-VII.3.5.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.5.3 SR1: "Data-name-1 is the name of a data record
      *> and must have an 01 level-number record description, with the
      *> same name, associated with it." The program without the
      *> violation; the control of 1985-SR-VII_3_5_3-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85AHC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85AHC1.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 DATA RECORD IS F1-REC.
       01  F1-REC.
           02  F1-FLD PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
