      *>--- conformance-case
      *> id: suite14_locale_date_not_eight_digits
      *> rules: [2002-AR-15.41.2-2, 2014-AR-15.48.2-2, AR-15.52.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9, A.4.12]
      *> source-format: fixed
      *>---
      *> §2014:15.48.2 AR2: "The content of argument-1 shall be a date
      *> in the same format as the year, month, and day returned in
      *> character positions 1 through 8 by the CURRENT-DATE function"
      *> CURRENT-DATE returns four digits of the year, two of the month
      *> and two of the day in positions 1 to 8. The first value has
      *> that form. A letter among the digits, hyphens, and two spaces
      *> at the end have not, so each sets the condition
      *> EC-ARGUMENT-FUNCTION (§2014:15.3 p5). A compiler that reads the
      *> digits it finds prints no condition.
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1J90LQD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D PIC X(8).
       01 R PIC X(40).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       D-P.
           DISPLAY "ARGUMENT CONDITION".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       M-1 SECTION.
       M-P.
           MOVE "20021231" TO D
           MOVE FUNCTION LOCALE-DATE(D) TO R
           DISPLAY "DIGITS"
           MOVE "2002123X" TO D
           MOVE FUNCTION LOCALE-DATE(D) TO R
           DISPLAY "LETTER"
           MOVE "2002-1-1" TO D
           MOVE FUNCTION LOCALE-DATE(D) TO R
           DISPLAY "HYPHENS"
           MOVE "200212" TO D
           MOVE FUNCTION LOCALE-DATE(D) TO R
           DISPLAY "SIX DIGITS"
           STOP RUN.
