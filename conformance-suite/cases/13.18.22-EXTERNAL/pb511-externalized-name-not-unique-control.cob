      *>--- conformance-case
      *> id: pb511-externalized-name-not-unique-control
      *> rules: [SR-13.18.22.3-2, 2014-SR-13.18.22.2-2,
      *>    2002-SR-13.16.20.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of pb511-externalized-name-not-unique: the same
      *> program without the violation, accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB511NUQC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DUP-A IS EXTERNAL AS "PB511DUP" PIC X(3).
       01  DUP-B IS EXTERNAL AS "PB511TWO" PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
