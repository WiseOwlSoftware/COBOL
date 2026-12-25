      *>--- conformance-case
      *> id: c13d-occurs-depending-not-global
      *> rules: [SR-13.18.38.3-18, 2014-SR-13.18.38.2-18,
      *>     2002-SR-13.16.36.2-17, 1985-SR-VI.5.8.3-9]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-depending-not-global-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR18: under a GLOBAL entry, data-name-1
      *> shall be a global name. N is not global.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D415.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  M PIC 9 VALUE 2 GLOBAL.
       01  R GLOBAL.
<<         05 T PIC X OCCURS 1 TO 3 DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
