      *>--- conformance-case
      *> id: rounded_past_the_largest_sbidi
      *> rules: [2014-GR-14.7.3.2-11]
      *> accept: [2014]
      *> requires: [A.3-1, A.3-2, A.3-10, A.3-14, A.3-46, A.4.12]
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
      *> b) of the rule: a value "that is nearer to zero than is allowed
      *> for an SBIDI or SDIDI respectively" gives EC-SIZE-UNDERFLOW,
      *> the size error condition, and the content is unchanged. The
      *> smallest nonzero value of an SBIDI is 2**-16494 (the same
      *> note), about 6.4752E-4966. INTERMEDIATE ROUNDING IS TRUNCATION
      *> makes that value of 6.49E-4966 (§2014:11.9.9.2 GR3 e).
      *> U: MODE IS TRUNCATION gives 6.4E-4966, below the smallest
      *>    value: size error, and E keeps its 1.
      *> A: MODE IS AWAY-FROM-ZERO gives 6.5E-4966, above it: stored.
      *> D: U with no phrase and checking on: the declarative keeps the
      *>    name of the condition, EC-SIZE-UNDERFLOW, and E its 1.
      *> Fails if only the limits of standard-decimal arithmetic are
      *> tested when a value is rounded, or if the condition of b) is
      *> EC-SIZE-OVERFLOW too.
       >>TURN EC-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M504SBR.
       OPTIONS.
           ARITHMETIC IS STANDARD-BINARY
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC +9.9E+9999.
       01  RAISED PIC X(20) VALUE "NONE".
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-DECL SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE.
       SIZE-P.
           MOVE FUNCTION EXCEPTION-STATUS TO RAISED
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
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
           MOVE 1 TO E
           COMPUTE E ROUNDED MODE IS TRUNCATION = 6.49E-4966
               ON SIZE ERROR DISPLAY "U SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "U STORED " E
           END-COMPUTE
           MOVE 1 TO E
           COMPUTE E ROUNDED MODE IS AWAY-FROM-ZERO = 6.49E-4966
               ON SIZE ERROR DISPLAY "A SIZE ERROR " E
               NOT ON SIZE ERROR DISPLAY "A STORED " E
           END-COMPUTE
           MOVE 1 TO E
           COMPUTE E ROUNDED MODE IS TRUNCATION = 6.49E-4966.
           DISPLAY "D " E " " RAISED
           STOP RUN.
