      *>--- conformance-case
      *> id: rounded_past_the_largest_sbidi
      *> rules: [2014-GR-14.7.3.2-11]
      *> accept: [2014]
      *> requires: [A.3-1, A.3-2, A.3-14]
      *> source-format: fixed
      *>---
      *> §2014:14.7.3.2 GR11 a), when standard-binary arithmetic is in
      *> effect: "If the rounding specification would result in a value
      *> that is farther from zero than is allowed for an SBIDI or SDIDI
      *> respectively, the EC-SIZE-OVERFLOW exception condition is set
      *> to exist, the size error condition exists, and the content of
      *> the resultant identifier is unchanged."
      *> The largest value of an SBIDI is 2**16384 - 2**16271
      *> (§2014:8.8.1.4.1, note 2), about 1.1897E+4932. The value
      *> 1.18E+4932 is below it.
      *> R: ROUNDED to two digits it is 1.2E+4932, above the largest
      *>    value: size error, and E keeps its 1.
      *> T: MODE IS TRUNCATION gives 1.1E+4932, which is stored.
      *> N: the negative value, the same size error.
      *> C: one power of ten lower, 1.2E+4931, is within the range.
      *> Fails if only the limit of standard-decimal arithmetic is
      *> tested when a value is rounded.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504SBR.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC +9.9E+9999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO E
           COMPUTE E ROUNDED = 1.18E+4932
               ON SIZE ERROR DISPLAY "R SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "R STORED " E
           END-COMPUTE
           MOVE 1 TO E
           COMPUTE E ROUNDED MODE IS TRUNCATION = 1.18E+4932
               ON SIZE ERROR DISPLAY "T SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "T STORED " E
           END-COMPUTE
           MOVE 1 TO E
           COMPUTE E ROUNDED = -1.18E+4932
               ON SIZE ERROR DISPLAY "N SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "N STORED " E
           END-COMPUTE
           MOVE 1 TO E
           COMPUTE E ROUNDED = 1.18E+4931
               ON SIZE ERROR DISPLAY "C SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "C STORED " E
           END-COMPUTE
           STOP RUN.
