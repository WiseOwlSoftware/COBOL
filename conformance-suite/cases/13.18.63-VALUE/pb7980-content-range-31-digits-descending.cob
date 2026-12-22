      *>--- conformance-case
      *> id: pb7980-content-range-31-digits-descending
      *> rules: [SR-13.18.63.3-38, 2014-SR-13.18.63.2-31,
      *>     2002-SR-13.16.61.2-28]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7980. A content-validation range of 31 digits that
      *> descends. "when literal-6 is of a class other than
      *> alphanumeric or national, the value of literal-5 shall be
      *> less than the value of literal-6" (§2002:13.16.61.2 SR28 a),
      *> §2014:13.18.63.2 SR31 a), §2023:13.18.63.3 SR38 a)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7980CD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9(31) VALUE 5.
          88 VALUES
             1234567890123456789012345678902
             THRU 1234567890123456789012345678901 VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "NOT REFUSED"
           STOP RUN.
