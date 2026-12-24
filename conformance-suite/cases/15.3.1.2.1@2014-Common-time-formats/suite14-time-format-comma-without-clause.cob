      *>--- conformance-case
      *> id: suite14-time-format-comma-without-clause
      *> rules: [2014-GR-15.3.1.2.1.2-p5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.3.1.2.1.2 p5: "A period is used as a decimal separator
      *> in a time format if the DECIMAL-POINT IS COMMA clause is not
      *> specified."
      *> The format separates the fraction with a comma, and no
      *> DECIMAL-POINT IS COMMA clause is present. GR-15_3_3_2-p5 is its
      *> 2023 twin. A compiler that accepts the program fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1U7NEA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T PIC X(40).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION FORMATTED-TIME("hh:mm:ss,s" 1)
               TO T
           STOP RUN.
