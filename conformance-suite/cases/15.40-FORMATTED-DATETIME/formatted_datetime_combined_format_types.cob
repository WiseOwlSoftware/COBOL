      *>--- conformance-case
      *> id: formatted_datetime_combined_format_types
      *> rules: [AR-15.40.3-2, RV-15.40.1-T1.2, 2014-AR-15.36.2-2,
      *>    2014-RV-15.36-T1.2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.36.2 AR2: "The content of argument-1 shall be a
      *> combined date and time format." The legal side: an extended
      *> and a basic combined format. The table of types of §2014:15.36
      *> makes the function alphanumeric for an alphanumeric argument-1
      *> and national for a national one.
      *>
      *> The value is national, so it is identifier-1 of a STRING
      *> statement whose other operands are national: SR1 of that
      *> statement requires all of them to be of class national if one
      *> is (§2014:14.9.39.2 SR1), and an alphanumeric value would be
      *> refused there. The receiving item is compared inside the
      *> program with a national literal.
      *>
      *> Integer date 1 is January 1, 1601 (§2014:15.5.1), and 45296
      *> seconds past midnight are 12:34:56.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E22.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(20).
       01  R PIC N(20) VALUE N"********************".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYY-MM-DDThh:mm:ss" 1 45296) TO X.
           DISPLAY X.
           MOVE FUNCTION FORMATTED-DATETIME
               ("YYYYMMDDThhmmss" 1 45296) TO X.
           DISPLAY X.
           STRING FUNCTION FORMATTED-DATETIME
               (N"YYYY-MM-DDThh:mm:ss" 1 45296)
               DELIMITED BY SIZE INTO R.
           IF R = N"1601-01-01T12:34:56*"
               DISPLAY "NATIONAL OK"
           ELSE
               DISPLAY "NATIONAL WRONG".
           STOP RUN.
