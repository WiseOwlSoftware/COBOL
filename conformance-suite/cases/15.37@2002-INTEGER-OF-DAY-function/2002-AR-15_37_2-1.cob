      *>--- conformance-case
      *> id: 2002-AR-15_37_2-1
      *> rules: [2002-AR-15.37.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.37.2 1): "Argument-1 shall be an integer of the
      *> form YYYYDDD": the year "shall be an integer greater than
      *> 1600 and less than 10000", the day "a positive integer less
      *> than 367 provided that it is valid for the year specified."
      *> 1601001 is day 1 of the integer dates. 366 is valid in 2000,
      *> a leap year: 400 years of the Gregorian calendar are 146097
      *> days, so 2000366 is day 146097. The year 1600, day 0, and
      *> day 366 of 2001 are not allowed, and a function argument
      *> that is not raises EC-ARGUMENT-FUNCTION (§2002:15.2).
      *> 2001365 is 365 days after 2000366, day 146462. Day 367 is
      *> not allowed even in a leap year, nor is the year 10000
      *> (10000001).
           >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IODARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R PIC 9(7) VALUE 0.
       01 R-E PIC Z(6)9.
       01 D PIC 9(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       H SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       H-P.
           DISPLAY "  RAISED"
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           COMPUTE R = FUNCTION INTEGER-OF-DAY (1601001)
           MOVE R TO R-E
           DISPLAY "1601001 " R-E
           COMPUTE R = FUNCTION INTEGER-OF-DAY (2000366)
           MOVE R TO R-E
           DISPLAY "2000366 " R-E
           DISPLAY "1600366"
           COMPUTE R = FUNCTION INTEGER-OF-DAY (1600366)
           DISPLAY "2000000"
           COMPUTE R = FUNCTION INTEGER-OF-DAY (2000000)
           DISPLAY "2001366"
           COMPUTE R = FUNCTION INTEGER-OF-DAY (2001366)
           DISPLAY "2001365"
           COMPUTE R = FUNCTION INTEGER-OF-DAY (2001365)
           MOVE R TO R-E
           DISPLAY "        " R-E
           DISPLAY "2000367"
           COMPUTE R = FUNCTION INTEGER-OF-DAY (2000367)
           DISPLAY "10000001"
           MOVE 10000001 TO D
           COMPUTE R = FUNCTION INTEGER-OF-DAY (D)
           DISPLAY "END"
           STOP RUN.
