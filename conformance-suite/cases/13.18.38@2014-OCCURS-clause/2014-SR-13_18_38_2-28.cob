      *>--- conformance-case
      *> id: 2014-SR-13_18_38_2-28
      *> rules: [2014-SR-13.18.38.2-28, SR-13.18.38.3-28]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: 2014-SR-13_18_38_2-28-control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.2 SR28 (§2023:13.18.38.3 SR28): integer-5, if
      *> both are present, shall be greater than integer-4. Here they
      *> are equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCDYEQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
<<         05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 3 TO 3.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
