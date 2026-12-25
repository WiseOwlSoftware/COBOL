      *>--- conformance-case
      *> id: r85-index-name-of-a-record
      *> rules: [1985-SR-VI.5.8.3-13]
      *> flag: {kind: syntax, at: [85]}
      *> control: r85-index-name-of-a-record-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.3 SR13: "The index-name identified by this phrase
      *> is not defined elsewhere since its allocation and format are
      *> dependent on the hardware and, not being data, cannot be
      *> associated with any data hierarchy." The SET statement names
      *> the index IA as an item of the record TAR.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85WBHF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TAR.
           05  TA PIC X OCCURS 4 TIMES INDEXED BY IA.
       PROCEDURE DIVISION.
       MAIN-P.
<<         SET IA OF TAR TO 2.
           DISPLAY "DONE".
           STOP RUN.
