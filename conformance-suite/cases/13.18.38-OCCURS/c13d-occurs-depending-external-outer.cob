      *>--- conformance-case
      *> id: c13d-occurs-depending-external-outer
      *> rules: [SR-13.18.38.3-21, 2014-SR-13.18.38.2-21,
      *>     2002-SR-13.16.36.2-19, 1985-SR-VI.5.8.3-8]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-depending-external-outer-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR21 (§1985:VI.5.8.3 SR8): in an external
      *> record data-name-1 shall have the external attribute and be
      *> described in the same data division. N is external and
      *> belongs to the containing program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D435.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 EXTERNAL GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 2 TO N
           CALL "C13D435I"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D435I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  M PIC 9 EXTERNAL.
       01  R EXTERNAL.
<<         05 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-I.
           DISPLAY "OK".
       END PROGRAM C13D435I.
       END PROGRAM C13D435.
