      *>--- conformance-case
      *> id: c13d-occurs-capacity-subscripted
      *> rules: [SR-13.18.38.3-31, 2014-SR-13.18.38.2-31]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: c13d-occurs-capacity-subscripted-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR31: data-name-3 shall not be subscripted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13D424.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4).
       01  R.
           05 G OCCURS 2.
               10 T PIC X OCCURS DYNAMIC CAPACITY IN C
                   FROM 2 TO 9.
       PROCEDURE DIVISION.
<<         MOVE C (1) TO N
           DISPLAY "OK"
           STOP RUN.
