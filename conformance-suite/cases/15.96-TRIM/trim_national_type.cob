      *>--- conformance-case
      *> id: trim_national_type
      *> rules: [RV-15.96.1-T1.3, 2014-RV-15.89-T1.3,
      *>    2014-RV-15.89.3-3,
      *>    RV-15.96.4-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.89, the table of types: a national argument gives a
      *> national function.
      *>
      *> The value is national, so it is identifier-1 of a STRING
      *> statement whose other operands are national: SR1 of that
      *> statement requires all of them to be of class national if one
      *> is (§2014:14.9.39.2 SR1), and an alphanumeric value would be
      *> refused there. The receiving item is compared inside the
      *> program with a national literal.
      *>
      *> TRIM removes the two leading and the three trailing spaces of
      *> the item and keeps the one between the words.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E30.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC N(10) VALUE N"  AB CD   ".
       01  R PIC N(8) VALUE N"********".
       PROCEDURE DIVISION.
       MAIN-P.
           STRING FUNCTION TRIM (A) DELIMITED BY SIZE INTO R.
           IF R = N"AB CD***"
               DISPLAY "NATIONAL OK"
           ELSE
               DISPLAY "NATIONAL WRONG".
           STOP RUN.
