      *>--- conformance-case
      *> id: formatted_time_literal_types
      *> rules: [AR-15.41.3-1, AR-15.41.3-2, RV-15.41.1-T1.1,
      *>    RV-15.41.1-T1.2, 2014-AR-15.37.2-1, 2014-AR-15.37.2-2,
      *>    2014-RV-15.37-T1.1, 2014-RV-15.37-T1.2, 2014-RV-15.6-T22.31,
      *>    2014-RV-15.37.3-1, RV-15.41.4-1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.37.2 AR1: "Argument-1 shall be a national or
      *> alphanumeric literal." AR2: "The content of argument-1 shall
      *> be a time format." The legal side of both: common time
      *> formats, extended and basic, a UTC format and an offset
      *> format, as literals of each class. The table of types of
      *> §2014:15.37 makes the function alphanumeric for an
      *> alphanumeric argument-1 and national for a national one.
      *>
      *> The value is national, so it is identifier-1 of a STRING
      *> statement whose other operands are national: SR1 of that
      *> statement requires all of them to be of class national if one
      *> is (§2014:14.9.39.2 SR1), and an alphanumeric value would be
      *> refused there. The receiving item is compared inside the
      *> program with a national literal.
      *>
      *> 45296 seconds past midnight are 12:34:56. With an offset of
      *> 120 minutes the UTC format gives the time two hours earlier
      *> (RV2), and the offset format gives the time as it is with
      *> +0200 after it (RV3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(12).
       01  R PIC N(10) VALUE N"**********".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME ("hh:mm:ss" 45296) TO X.
           DISPLAY X.
           MOVE FUNCTION FORMATTED-TIME ("hhmmss" 45296) TO X.
           DISPLAY X.
           MOVE FUNCTION FORMATTED-TIME ("hh:mm:ssZ" 45296 120) TO X.
           DISPLAY X.
           MOVE FUNCTION FORMATTED-TIME ("hhmmss+hhmm" 45296 120)
               TO X.
           DISPLAY X.
           STRING FUNCTION FORMATTED-TIME (N"hh:mm:ss" 45296)
               DELIMITED BY SIZE INTO R.
           IF R = N"12:34:56**"
               DISPLAY "NATIONAL OK"
           ELSE
               DISPLAY "NATIONAL WRONG".
           STOP RUN.
