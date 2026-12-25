      *>--- conformance-case
      *> id: set_content_limited_by_the_arithmetic
      *> rules: [GR-14.9.39.4-32, GR-14.9.39.4-36, 2014-GR-14.9.35.3-32,
      *>    2014-GR-14.9.35.3-36, GR-8.8.4.4.4-3, 2014-GR-8.8.4.1.3.3-3]
      *> accept: {from: 2014}
      *> requires: [A.3-2, A.3-19]
      *> source-format: fixed
      *>---
      *> Fails if IN-ARITHMETIC-RANGE is ignored: the value of the item
      *> is then beyond the arithmetic.
      *> §2023:14.9.39.4 GR32 and GR36 (§2014:14.9.35.3 GR32 and GR36):
      *> without the phrase the content is the limit of the item, with
      *> it the limit of the arithmetic where that is closer to zero,
      *> for NEAREST-TO-ZERO farther from it.
      *> FLOAT-DECIMAL-34 goes to about 1.0E+6145 and down to 1.0E-6176;
      *> standard-binary arithmetic goes to about 1.2E+4932 and down to
      *> about 6.5E-4966 (§2014:8.8.1.4.1). The class condition
      *> IN-ARITHMETIC-RANGE tells whether the content is within the
      *> arithmetic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SETCLIM.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 F USAGE FLOAT-DECIMAL-34.
       PROCEDURE DIVISION.
       M-P.
           SET CONTENT OF F TO FARTHEST-FROM-ZERO
           PERFORM SHOW
           SET CONTENT OF F TO FARTHEST-FROM-ZERO IN-ARITHMETIC-RANGE
           PERFORM SHOW
           SET CONTENT OF F TO NEAREST-TO-ZERO
           PERFORM SHOW
           SET CONTENT OF F TO NEAREST-TO-ZERO IN-ARITHMETIC-RANGE
           PERFORM SHOW
           STOP RUN.
       SHOW.
           IF F IS IN-ARITHMETIC-RANGE
               DISPLAY "WITHIN"
           ELSE
               DISPLAY "BEYOND"
           END-IF.
