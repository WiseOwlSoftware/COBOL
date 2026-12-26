      *>--- conformance-case
      *> id: 2002-AR-15_81_2-1
      *> rules: [2002-AR-15.81.2-1, 2002-AR-15.81.2-2,
      *>    2002-AR-15.81.2-4, 2002-AR-15.81.2-6, 2002-RV-15.81.3-2,
      *>    AR-15.100.3-1, AR-15.100.3-4, AR-15.100.3-6,
      *>    2014-AR-15.93.2-1, 2014-AR-15.93.2-4, 2014-AR-15.93.2-6,
      *>    2014-RV-15.93.3-2, RV-15.100.4-2, AR-15.100.3-2]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:15.81.3 2): with maximum-year the sum of argument-2
      *> and argument-3, the value is argument-1 + 100 * INTEGER
      *> (maximum-year / 100) when MOD (maximum-year, 100) >=
      *> argument-1, and 100 less otherwise. The rule's NOTE 1: (4,
      *> 23) in 1995 is 2004, and (98, -15) in 2008 is 1898. (0, 50,
      *> 2000) is 2000, for 50 >= 0; (99, 0, 9999) is 9999; (5, 50,
      *> 1650), maximum 1700, is 1605. §2002:15.81.2: argument-1 is
      *> "a nonnegative integer that is less than 100" (1),
      *> argument-3 is "greater than 1600 and less than 10000" (4),
      *> and the sum of arguments 2 and 3 is "less than 10000 and
      *> greater than 1699" (6). The values just outside, 100, -1,
      *> 1600, 10000, and the sums 1699 and 10000, are argument
      *> errors, EC-ARGUMENT-FUNCTION (§2002:15.2). Argument-2 is an
      *> integer of either sign (2).
           >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. YTYARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 M15 PIC S9(3) VALUE -15.
       01 M1 PIC S9(3) VALUE -1.
       01 R PIC 9(4) VALUE 0.
       01 R-E PIC Z(3)9.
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
           COMPUTE R = FUNCTION YEAR-TO-YYYY (4, 23, 1995)
           MOVE R TO R-E
           DISPLAY "A " R-E
           COMPUTE R = FUNCTION YEAR-TO-YYYY (98, M15, 2008)
           MOVE R TO R-E
           DISPLAY "B " R-E
           COMPUTE R = FUNCTION YEAR-TO-YYYY (0, 50, 2000)
           MOVE R TO R-E
           DISPLAY "C " R-E
           COMPUTE R = FUNCTION YEAR-TO-YYYY (99, 0, 9999)
           MOVE R TO R-E
           DISPLAY "D " R-E
           COMPUTE R = FUNCTION YEAR-TO-YYYY (5, 50, 1650)
           MOVE R TO R-E
           DISPLAY "E " R-E
           DISPLAY "ARGUMENT-1 100"
           COMPUTE R = FUNCTION YEAR-TO-YYYY (100, 50, 2000)
           DISPLAY "ARGUMENT-1 -1"
           COMPUTE R = FUNCTION YEAR-TO-YYYY (M1, 50, 2000)
           DISPLAY "ARGUMENT-3 1600"
           COMPUTE R = FUNCTION YEAR-TO-YYYY (5, 200, 1600)
           DISPLAY "ARGUMENT-3 10000"
           COMPUTE R = FUNCTION YEAR-TO-YYYY (5, M15, 10000)
           DISPLAY "SUM 1699"
           COMPUTE R = FUNCTION YEAR-TO-YYYY (5, 49, 1650)
           DISPLAY "SUM 10000"
           COMPUTE R = FUNCTION YEAR-TO-YYYY (5, 1, 9999)
           STOP RUN.
