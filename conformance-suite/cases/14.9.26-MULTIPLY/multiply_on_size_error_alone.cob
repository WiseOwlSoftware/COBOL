      *>--- conformance-case
      *> id: multiply_on_size_error_alone
      *> rules: [FMT-14.9.26.2, 2014-FMT-14.9.25.1,
      *>    2002-FMT-14.8.25.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.26.2: ON SIZE ERROR and NOT ON SIZE ERROR are
      *> alternatives in choice indicators, so either may be written
      *> alone. Each format has ON SIZE ERROR without the other one.
      *> The products 81 and 27 have two digits and S one, so the
      *> phrase is executed and S keeps its 3 (§2023:14.7.5). The
      *> product 9 fits, the phrase is not executed, and S is 9.
      *> Fails if ON SIZE ERROR needs NOT ON SIZE ERROR beside it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7MU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S PIC 9 VALUE 3.
       01 S-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MULTIPLY 9 BY 9 GIVING S
               ON SIZE ERROR DISPLAY "GIVING: SIZE ERROR"
           END-MULTIPLY
           MOVE S TO S-E
           DISPLAY "GIVING: " S-E
           MULTIPLY 9 BY S
               ON SIZE ERROR DISPLAY "BY: SIZE ERROR"
           END-MULTIPLY
           MOVE S TO S-E
           DISPLAY "BY: " S-E
           MULTIPLY 3 BY 3 GIVING S
               ON SIZE ERROR DISPLAY "GIVING: SIZE ERROR AGAIN"
           END-MULTIPLY
           MOVE S TO S-E
           DISPLAY "GIVING: " S-E
           STOP RUN.
