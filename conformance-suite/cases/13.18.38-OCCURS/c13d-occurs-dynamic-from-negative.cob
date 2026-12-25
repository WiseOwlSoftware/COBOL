      *>--- conformance-case
      *> id: c13d-occurs-dynamic-from-negative
      *> rules: [SR-13.18.38.3-28, 2014-SR-13.18.38.2-28]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-occurs-dynamic-from-negative-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR28: integer-4 shall be nonnegative. Here
      *> it is -1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D422.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T PIC X OCCURS DYNAMIC FROM -1 TO 3.
       PROCEDURE DIVISION.
           DISPLAY "OK"
           STOP RUN.
