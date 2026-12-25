      *>--- conformance-case
      *> id: formatted_date_national_type
      *> rules: [RV-15.39.1-T1.2, 2014-RV-15.35-T1.2,
      *>    2014-AR-15.35.2-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.35, the table of types: "The type of this function
      *> depends on the type of argument-1"; a national argument-1
      *> gives a national function.
      *>
      *> The value is national, so it is identifier-1 of a STRING
      *> statement whose other operands are national: SR1 of that
      *> statement requires all of them to be of class national if one
      *> is (§2014:14.9.39.2 SR1), and an alphanumeric value would be
      *> refused there. The receiving item is compared inside the
      *> program with a national literal.
      *>
      *> Integer date 1 is January 1, 1601 (§2014:15.5.1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E21.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R PIC N(12) VALUE N"************".
       PROCEDURE DIVISION.
       MAIN-P.
           STRING FUNCTION FORMATTED-DATE (N"YYYY-MM-DD" 1)
               DELIMITED BY SIZE INTO R.
           IF R = N"1601-01-01**"
               DISPLAY "NATIONAL OK"
           ELSE
               DISPLAY "NATIONAL WRONG".
           STOP RUN.
