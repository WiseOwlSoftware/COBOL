      *>--- conformance-case
      *> id: c13d-occurs-odo-followed-by-sibling
      *> rules: [SR-13.18.38.3-22, 2014-SR-13.18.38.2-22,
      *>     2002-SR-13.16.36.2-20, 1985-SR-VI.5.8.3-10]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13d-occurs-odo-followed-by-sibling-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR22: the subject of an occurs-depending
      *> entry may be followed in its record only by entries
      *> subordinate to it. Z is not subordinate to T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D419.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R.
<<         05 T PIC X OCCURS 1 TO 3 DEPENDING ON N. 05 Z PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
