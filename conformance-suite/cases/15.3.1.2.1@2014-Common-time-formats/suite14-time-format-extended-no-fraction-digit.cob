      *>--- conformance-case
      *> id: suite14-time-format-extended-no-fraction-digit
      *> rules: [2014-GR-15.3.1.2.1.2-p2]
      *> flag: {kind: syntax, at: [2014], why: "The format is a literal,
      *>     so its form is known at compile time"}
      *> control: suite14_time_format_fraction_shapes
      *> source-format: fixed
      *>---
      *> §2014:15.3.1.2.1.2 p2: "at least one lowercase 's' character
      *> representing a digit in the decimal fraction portion of the
      *> seconds subfield"
      *> The extended format ends at its decimal separator.
      *> GR-15_3_3_2-p2 is its 2023 twin. A compiler that accepts the
      *> program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1JGDJXW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE FUNCTION FORMATTED-TIME("hh:mm:ss." 1)
               TO T
           STOP RUN.
