*>--- conformance-case
*> id: pb8313_infinite_integer_argument
*> rules: [AR-15.3-6, DOC-A.1-90, AR-15.36.3-1, AR-15.75.3-1, AR-15.100.3-1]
*> accept: {from: 2002}
*> requires: [A.3-22, A.4.12]
*> source-format: free
*> portable: unverified
*>---
*> NOT PORTABLE: the infinity an unchecked product leaves in a FLOAT-LONG item is the implementor's (§2023:14.7.5 case 5), and so is
*> the result of a function whose argument rule is broken while the condition is not checked (§2023:15.3 rule 14, A.1 item 90).
      *> kb/Work PB8313: an argument that shall be an integer and is an infinity.
      *>
      *> ISO 15.3 asks of an integer argument "An arithmetic expression that will always result in an integer value". FUNCTION
      *> INTEGER of an infinity is the infinity, which is no integer, so the argument rule of every function below is broken:
      *> - unchecked, the result is the zero value of the function's type (A.1 item 90), and 1 for the two TEST functions,
      *>   whose 0 says that the argument is a valid date;
      *> - checked, EC-ARGUMENT-FUNCTION is raised; the declarative resumes at the next statement and R keeps 5.
      *> At COBOL-2023 FUNCTION INTEGER itself has no value for an infinity (15.44.4 r1) and is the reference in error (15.3, "an
      *> incorrect value for that argument or for the returned value"; kb/Work PB9757): checked, the condition is its own; unchecked,
      *> its result is 0, and each function below has the value it has for 0, factorial 1 and the year 00 in the window of 50 years.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8313INF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D FLOAT-LONG VALUE 1.0E+200.
       01 I FLOAT-LONG.
       01 M FLOAT-LONG.
       01 W PIC S9(5) VALUE 12.
       01 R PIC 9(9).
       01 RAISED PIC 99 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-S SECTION.
           USE AFTER EXCEPTION CONDITION EC-ARGUMENT-FUNCTION.
       D-P.
           ADD 1 TO RAISED
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           COMPUTE I = D * D
           COMPUTE M = - I
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION INTEGER (I))
           DISPLAY "FACTORIAL " R
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION INTEGER (FUNCTION MAX (I W)))
           DISPLAY "FACTORIAL OF MAX " R
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION INTEGER (M))
           DISPLAY "FACTORIAL MINUS " R
           COMPUTE R = FUNCTION RANDOM (FUNCTION INTEGER (I))
           DISPLAY "RANDOM " R
           COMPUTE R = FUNCTION YEAR-TO-YYYY (FUNCTION INTEGER (I))
           DISPLAY "YEAR-TO-YYYY " R
           COMPUTE R = FUNCTION YEAR-TO-YYYY (5 FUNCTION INTEGER (I))
           DISPLAY "YEAR-TO-YYYY 2 " R
           COMPUTE R = FUNCTION YEAR-TO-YYYY (5 50 FUNCTION INTEGER (I))
           DISPLAY "YEAR-TO-YYYY 3 " R
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD (50101 FUNCTION INTEGER (I))
           DISPLAY "DATE-TO-YYYYMMDD 2 " R
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD (5001 FUNCTION INTEGER (I))
           DISPLAY "DAY-TO-YYYYDDD 2 " R
           COMPUTE R = FUNCTION ANNUITY (0.5 FUNCTION INTEGER (I))
           DISPLAY "ANNUITY 2 " R
           COMPUTE R = FUNCTION ANNUITY (0.5 FUNCTION INTEGER (FUNCTION MAX (I W)))
           DISPLAY "ANNUITY 2 OF MAX " R
           COMPUTE R = FUNCTION DATE-OF-INTEGER (FUNCTION INTEGER (I))
           DISPLAY "DATE-OF-INTEGER " R
           COMPUTE R = FUNCTION INTEGER-OF-DATE (FUNCTION INTEGER (I))
           DISPLAY "INTEGER-OF-DATE " R
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (I) 7)
           DISPLAY "MOD " R
           COMPUTE R = FUNCTION MOD (7 FUNCTION INTEGER (I))
           DISPLAY "MOD 2 " R
           COMPUTE R = FUNCTION TEST-DATE-YYYYMMDD (FUNCTION INTEGER (I))
           DISPLAY "TEST-DATE-YYYYMMDD " R
           COMPUTE R = FUNCTION TEST-DAY-YYYYDDD (FUNCTION INTEGER (I))
           DISPLAY "TEST-DAY-YYYYDDD " R
       >>TURN EC-ARGUMENT-FUNCTION CHECKING ON
           MOVE 5 TO R
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION INTEGER (I))
           DISPLAY "CHECKED FACTORIAL " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION INTEGER (FUNCTION MAX (I W)))
           DISPLAY "CHECKED FACTORIAL OF MAX " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION FACTORIAL (FUNCTION INTEGER (M))
           DISPLAY "CHECKED FACTORIAL MINUS " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION RANDOM (FUNCTION INTEGER (I))
           DISPLAY "CHECKED RANDOM " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION YEAR-TO-YYYY (FUNCTION INTEGER (I))
           DISPLAY "CHECKED YEAR-TO-YYYY " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION YEAR-TO-YYYY (5 FUNCTION INTEGER (I))
           DISPLAY "CHECKED YEAR-TO-YYYY 2 " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION YEAR-TO-YYYY (5 50 FUNCTION INTEGER (I))
           DISPLAY "CHECKED YEAR-TO-YYYY 3 " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION DATE-TO-YYYYMMDD (50101 FUNCTION INTEGER (I))
           DISPLAY "CHECKED DATE-TO-YYYYMMDD 2 " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION DAY-TO-YYYYDDD (5001 FUNCTION INTEGER (I))
           DISPLAY "CHECKED DAY-TO-YYYYDDD 2 " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION ANNUITY (0.5 FUNCTION INTEGER (I))
           DISPLAY "CHECKED ANNUITY 2 " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION ANNUITY (0.5 FUNCTION INTEGER (FUNCTION MAX (I W)))
           DISPLAY "CHECKED ANNUITY 2 OF MAX " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION DATE-OF-INTEGER (FUNCTION INTEGER (I))
           DISPLAY "CHECKED DATE-OF-INTEGER " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION INTEGER-OF-DATE (FUNCTION INTEGER (I))
           DISPLAY "CHECKED INTEGER-OF-DATE " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION MOD (FUNCTION INTEGER (I) 7)
           DISPLAY "CHECKED MOD " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION MOD (7 FUNCTION INTEGER (I))
           DISPLAY "CHECKED MOD 2 " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION TEST-DATE-YYYYMMDD (FUNCTION INTEGER (I))
           DISPLAY "CHECKED TEST-DATE-YYYYMMDD " R " " RAISED
           MOVE 5 TO R
           COMPUTE R = FUNCTION TEST-DAY-YYYYDDD (FUNCTION INTEGER (I))
           DISPLAY "CHECKED TEST-DAY-YYYYDDD " R " " RAISED
           STOP RUN.
