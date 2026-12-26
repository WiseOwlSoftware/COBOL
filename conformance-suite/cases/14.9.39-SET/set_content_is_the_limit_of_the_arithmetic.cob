      *>--- conformance-case
      *> id: set_content_is_the_limit_of_the_arithmetic
      *> rules: [GR-14.9.39.4-32, GR-14.9.39.4-36, 2014-GR-14.9.35.3-32,
      *>    2014-GR-14.9.35.3-36]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-2, A.3-19]
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR32 b (§2014:14.9.35.3 GR32 b): with the
      *> phrase IN-ARITHMETIC-RANGE the content is the value farthest
      *> from zero that the item permits, or that the mode of arithmetic
      *> permits, "whichever is closer to zero"; GR36 b likewise for the
      *> value nearest to zero, "whichever is farther from zero".
      *> FLOAT-DECIMAL-34 goes to about 1.0E+6145 and down to 1.0E-6176,
      *> so the limits of standard-binary arithmetic decide. They are
      *> 2**16384 - 2**16271, about 1.1897E+4932, and 2**-16494, about
      *> 6.5E-4966 (§2014:8.8.1.4.1, note 2; §2023:8.8.1.4.2). The
      *> smallest normalized value, 2**-16382, is about 3.4E-4932.
      *> Fails if the content is only some value within the arithmetic,
      *> such as the largest or the smallest of FLOAT-BINARY-64, about
      *> 1.8E+308 and 4.9E-324.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCLIMV.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-DECIMAL-34.
       PROCEDURE DIVISION.
       M-P.
           SET CONTENT OF F TO FARTHEST-FROM-ZERO IN-ARITHMETIC-RANGE
           IF F > 1.18E+4932
               DISPLAY "FARTHEST: AT THE LIMIT"
           ELSE
               DISPLAY "FARTHEST: TOO SMALL"
           END-IF
           PERFORM SHOW
           SET CONTENT OF F TO NEAREST-TO-ZERO IN-ARITHMETIC-RANGE
           IF F > 0 AND F < 1.0E-4931
               DISPLAY "NEAREST: AT THE LIMIT"
           ELSE
               DISPLAY "NEAREST: TOO LARGE"
           END-IF
           PERFORM SHOW
           STOP RUN.
       SHOW.
           IF F IS IN-ARITHMETIC-RANGE
               DISPLAY "WITHIN"
           ELSE
               DISPLAY "BEYOND"
           END-IF.
