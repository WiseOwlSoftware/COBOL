      *>--- conformance-case
      *> id: data-records-second-name-of-level-02-85
      *> rules: [1985-SR-VII.3.5.3-1]
      *> flag: {kind: syntax, at: [85]}
      *> control: data-records-second-name-of-level-02-85-control
      *> source-format: fixed
      *>---
      *> §1985:VII.3.5.3 SR1: "Data-name-1 is the name of a data
      *> record and must have an 01 level-number record description,
      *> with the same name, associated with it." The first data-name
      *> of the clause is that of a record, the second one is that of
      *> an item of level 02. Fails if a compiler checks only the
      *> first data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M607DRF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "M607DRF.DAT".
       DATA DIVISION.
       FILE SECTION.
<<     FD  F1 DATA RECORDS ARE F1-REC F1-FLD.
       01  F1-REC.
           02  F1-FLD PIC X(5).
       01  F1-REC-2 PIC X(5).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
