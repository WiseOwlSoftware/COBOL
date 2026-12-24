      *>--- conformance-case
      *> id: 2014-RV-15_11_3-1
      *> rules: [2014-RV-15.11.3-1, 2014-FMT-15.11.1]
      *> accept: [2014]
      *> requires: [2014-A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.11.3 RV1 (ATAN function). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATANBND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PIH PIC S9V9(18) VALUE 1.570796326794896619.
       01 R PIC S9V9(18).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ATAN(10 ** 30).
           IF R < PIH DISPLAY "UPPER IN" ELSE
               DISPLAY "UPPER OUT" END-IF.
           IF R > 1.5707963267
               DISPLAY "UPPER NEAR" ELSE
               DISPLAY "UPPER FAR" END-IF.
           COMPUTE R = FUNCTION ATAN(- (10 ** 30)).
           IF R > - PIH DISPLAY "LOWER IN" ELSE
               DISPLAY "LOWER OUT" END-IF.
           IF R < -1.5707963267
               DISPLAY "LOWER NEAR" ELSE
               DISPLAY "LOWER FAR" END-IF.
           CALL "ATANBNDD".
           STOP RUN.
       END PROGRAM ATANBND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ATANBNDD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PIH PIC S9V9(18) VALUE 1.570796326794896619.
       01 R PIC S9V9(18).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ATAN(10 ** 30).
           IF R < PIH DISPLAY "UPPER IN" ELSE
               DISPLAY "UPPER OUT" END-IF.
           IF FUNCTION ATAN(10 ** 30) < PIH
               DISPLAY "UPPER DIRECT IN" ELSE
               DISPLAY "UPPER DIRECT OUT" END-IF.
           IF R > 1.5707963267
               DISPLAY "UPPER NEAR" ELSE
               DISPLAY "UPPER FAR" END-IF.
           COMPUTE R = FUNCTION ATAN(- (10 ** 30)).
           IF R > - PIH DISPLAY "LOWER IN" ELSE
               DISPLAY "LOWER OUT" END-IF.
           IF FUNCTION ATAN(- (10 ** 30)) > - PIH
               DISPLAY "LOWER DIRECT IN" ELSE
               DISPLAY "LOWER DIRECT OUT" END-IF.
           IF R < -1.5707963267
               DISPLAY "LOWER NEAR" ELSE
               DISPLAY "LOWER FAR" END-IF.
           GOBACK.
       END PROGRAM ATANBNDD.
