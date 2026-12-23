      *>--- conformance-case
      *> id: pb7980-range-36-digits-descending
      *> rules: [SR-13.18.63.3-26, 2014-SR-13.18.63.2-21]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7980. A range of floating-point literals whose
      *> significands have 36 digits, the most COBOL-2014 and
      *> COBOL-2023 admit, and which differ in the last one. "when
      *> literal-2 is of a class other than alphanumeric or national,
      *> the value of literal-2 shall be less than the value of
      *> literal-3" (§2002:13.16.61.2 SR18 a), §2014:13.18.63.2 SR21
      *> a), §2023:13.18.63.3 SR26 a)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7980R36.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE FLOAT-LONG VALUE 20.
          88 C VALUE 1.00000000000000000000000000000000002E1
          THRU 1.00000000000000000000000000000000001E1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED"
           STOP RUN.
