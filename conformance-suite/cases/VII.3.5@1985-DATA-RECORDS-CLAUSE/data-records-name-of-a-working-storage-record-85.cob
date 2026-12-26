      *>--- conformance-case
      *> id: data-records-name-of-a-working-storage-record-85
      *> rules: [1985-SR-VII.3.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-SR-VII_3_5_3-1-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.5.3 SR1: "Data-name-1 is the name of a data record
      *> and must have an 01 level-number record description, with the
      *> same name, associated with it." WS-REC has the level-number 01
      *> and is no record of F1: its description is in the
      *> Working-Storage Section.
      *> Fails if data-name-1 is looked up among all the 01 items of
      *> the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85AHW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "R85AHW1.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 DATA RECORD IS WS-REC.
       01  F1-REC.
           02  F1-FLD PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
