      *>--- conformance-case
      *> id: pb7656_locale_date_year_floor_2002
      *> rules: [2002-AR-15.41.2-2, 2014-AR-15.48.2-2]
      *> accept: [2002, 2014]
      *> requires: [2014-A.3-40, 2014-A.4.8, 2014-A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB7656 - the first year LOCALE-DATE takes.
      *> §2002:15.41.2 AR2: argument-1 "shall be a date in the same
      *> format as the year, month, and day returned in character
      *> positions 1 through 8 by the CURRENT-DATE function and shall be
      *> valid according to the definition of a returned value from that
      *> function", and §2002:15.16.2 RV1 gives positions 1-4 as "Four
      *> numeric digits of the year in the Gregorian calendar".
      *> Positions 1-8 are the standard date form YYYYMMDD (§2002:15.4),
      *> and the standard's own test of "a valid date in the Gregorian
      *> calendar" in that form, TEST-DATE-YYYYMMDD (§2002:15.73),
      *> answers that a year below 1601 is not valid (§2002:15.73.3 RV1,
      *> NOTE 1: "The year is not within the range 1601 to 9999"). So
      *> 16010101 is valid and 16001231 breaks AR2, which sets
      *> EC-ARGUMENT-FUNCTION (§2002:15.2). COBOL-2014 and COBOL-2023
      *> word both rules the same. Expected:
      *>   A LOCALE-DATE("16010101") runs with no exception
      *>   B LOCALE-DATE("16001231") raises EC-ARGUMENT-FUNCTION
      *>   C TEST-DATE-YYYYMMDD(16001231) is 1, the same floor
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7656A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FIRST-YEAR PIC X(8) VALUE "16010101".
       01 BELOW      PIC X(8) VALUE "16001231".
       01 R          PIC X(40).
       01 T          PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       ARG-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       ARG-ERR-P.
           DISPLAY "ARG-ERROR".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           DISPLAY "A"
           MOVE FUNCTION LOCALE-DATE(FIRST-YEAR) TO R
           DISPLAY "AFTER-A"
           DISPLAY "B"
           MOVE FUNCTION LOCALE-DATE(BELOW) TO R
           DISPLAY "AFTER-B"
           MOVE FUNCTION TEST-DATE-YYYYMMDD(16001231) TO T
           IF T = 1
               DISPLAY "C 1"
           ELSE
               DISPLAY "C NOT 1"
           END-IF
           STOP RUN.
