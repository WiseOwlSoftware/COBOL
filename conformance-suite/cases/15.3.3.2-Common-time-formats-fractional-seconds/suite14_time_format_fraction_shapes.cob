      *>--- conformance-case
      *> id: suite14_time_format_fraction_shapes
      *> rules: [2014-GR-15.3.1.2.1.2-p1, GR-15.3.3.2-p1,
      *>    2014-GR-15.3.1.2.1.2-p2, GR-15.3.3.2-p2,
      *>    2014-GR-15.3.1.2.1.2-p5, GR-15.3.3.2-p5, RV-15.6-T21.35]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.3.1.2.1.2 p1: "The decimal separator does not appear
      *> in the data associated with a basic common time format with
      *> fractional seconds representation."
      *> §2014:15.3.1.2.1.2 p2: "The two colon characters and the
      *> decimal separator appear in the data associated with an
      *> extended common time format with fractional seconds
      *> representation."
      *> §2014:15.3.1.2.1.2 p5: "A period is used as a decimal separator
      *> in a time format if the DECIMAL-POINT IS COMMA clause is not
      *> specified."
      *> 45296.5 seconds past midnight are 12:34:56.5. The basic form
      *> drops the separator from the data and the extended form keeps
      *> its two colons and its separator, a period since the program
      *> has no DECIMAL-POINT IS COMMA clause. One fraction digit is the
      *> minimum of each format. A compiler that asks for more digits,
      *> keeps the separator in the basic form or drops it from the
      *> extended form prints another line.
      *> Data with a comma in the place of the separator do not match
      *> the format, whose separator is the period: the first error is
      *> at character 9. A compiler that reads either separator,
      *> whatever the clause says, gives 0.
      *> Data with hyphens in the place of the two colons do not match
      *> either: the first error is at character 3, and at character 6
      *> when the second colon alone is replaced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W76P92Q.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC 9(5)V9(3) VALUE 45296.5.
       01 B PIC X(9).
       01 E PIC X(12).
       01 N PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("hhmmss.s" S) TO B
           DISPLAY "BASIC=[" B "]"
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss.s" S) TO E
           DISPLAY "EXTENDED=[" E "]"
           MOVE FUNCTION FORMATTED-TIME("hhmmss.sss" S) TO B
           DISPLAY "BASIC3=[" B "]"
           COMPUTE N = FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss.s"
               "12:34:56.5")
           DISPLAY "PERIOD=" N
           COMPUTE N = FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss.s"
               "12:34:56,5")
           DISPLAY "COMMA=" N
           COMPUTE N = FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss.s"
               "12-34-56.5")
           DISPLAY "HYPHENS=" N
           COMPUTE N = FUNCTION TEST-FORMATTED-DATETIME("hh:mm:ss.s"
               "12:34-56.5")
           DISPLAY "HYPHEN=" N
           STOP RUN.
