      *>--- conformance-case
      *> id: c13d-occurs-dynamic-to-not-greater
      *> rules: [SR-13.18.38.3-28, 2014-SR-13.18.38.2-28]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-occurs-dynamic-to-not-greater-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR28: integer-5 shall be greater than
      *> integer-4. Here integer-4 is 5 and integer-5 is 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D421.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T PIC X OCCURS DYNAMIC FROM 5 TO 3.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
