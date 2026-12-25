      *>--- conformance-case
      *> id: c13d-occurs-depending-not-external
      *> rules: [SR-13.18.38.3-21, 2014-SR-13.18.38.2-21,
      *>     2002-SR-13.16.36.2-19, 1985-SR-VI.5.8.3-8]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-depending-not-external-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR21: in a record with the EXTERNAL clause,
      *> data-name-1 shall reference a data item with the external
      *> attribute. N has none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D418.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9.
       01  M PIC 9 EXTERNAL.
       01  R EXTERNAL.
<<         05 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
