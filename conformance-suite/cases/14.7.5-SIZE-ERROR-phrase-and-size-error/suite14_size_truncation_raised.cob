      *>--- conformance-case
      *> id: suite14_size_truncation_raised
      *> rules: [GR-14.7.5-L3.4, 2014-GR-14.7.4-L3.4,
      *>    GR-14.6.13.1.6-T13.139, 2002-GR-14.5.12.1.5-T14.103,
      *>    2014-GR-14.6.12.1.5-T14.114, 2002-GR-14.6.4-L3.3]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:14.7.4, when the size error condition exists and no SIZE
      *> ERROR phrase is specified: "if the result of the arithmetic
      *> statement is a value further from zero than permitted for the
      *> associated resultant data item, the EC-SIZE-TRUNCATION
      *> exception condition is set to exist".
      *> Each statement has no SIZE ERROR phrase, and checking for the
      *> condition is on. The USE procedure shows the condition raised
      *> and resumes at the next statement, so nothing depends on what
      *> the receiver holds afterwards.
      *> 1: 9 + 1 in PIC 9. 2: -99 - 1 in PIC S99, further from zero on
      *> the other side. 3: 25 * 4 in PIC S99. 4: 99.94 is within PIC
      *> S99 after truncation, 5: 99.95 rounded to one decimal place is
      *> 100.0, "after radix point alignment and any applicable
      *> rounding specifications". 6: -99 is permitted. A value of the
      *> sending side alone raises nothing: 4 and 6 are quiet.
        >>TURN EC-SIZE-TRUNCATION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14SZTRR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U  PIC 9.
       01  S  PIC S9(2).
       01  D  PIC S9(2)V9.
       01  V  PIC S9(2)V9(2).
       PROCEDURE DIVISION.
       DECLARATIVES.
       SIZE-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-SIZE-TRUNCATION.
       SIZE-P.
           DISPLAY "   " FUNCTION EXCEPTION-STATUS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "1"
           MOVE 9 TO U
           ADD 1 TO U
           DISPLAY "2"
           MOVE -99 TO S
           SUBTRACT 1 FROM S
           DISPLAY "3"
           MOVE 25 TO S
           MULTIPLY 4 BY S
           DISPLAY "4"
           MOVE 99.94 TO V
           COMPUTE S = V
           DISPLAY "5"
           MOVE 99.95 TO V
           COMPUTE D ROUNDED = V
           DISPLAY "6"
           MOVE -98 TO S
           ADD -1 TO S
           DISPLAY "END"
           STOP RUN.
