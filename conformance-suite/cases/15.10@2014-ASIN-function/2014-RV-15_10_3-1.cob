      *>--- conformance-case
      *> id: 2014-RV-15_10_3-1
      *> rules: [2014-RV-15.10.3-1, 2014-FMT-15.10.1]
      *> accept: [2014]
      *> requires: [2014-A.3-3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:15.10.3 RV1 (ASIN function). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r22 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASINBND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PIH PIC S9V9(18) VALUE 1.570796326794896619.
       01 R PIC S9V9(18).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ASIN(1).
           IF R <= PIH DISPLAY "UPPER IN" ELSE
               DISPLAY "UPPER OUT" END-IF.
           IF R > 1.5707963267
               DISPLAY "UPPER NEAR" ELSE
               DISPLAY "UPPER FAR" END-IF.
           COMPUTE R = FUNCTION ASIN(-1).
           IF R >= - PIH DISPLAY "LOWER IN" ELSE
               DISPLAY "LOWER OUT" END-IF.
           IF R < -1.5707963267
               DISPLAY "LOWER NEAR" ELSE
               DISPLAY "LOWER FAR" END-IF.
           CALL "ASINBNDD".
           STOP RUN.
       END PROGRAM ASINBND.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASINBNDD.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PIH PIC S9V9(18) VALUE 1.570796326794896619.
       01 R PIC S9V9(18).
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE R = FUNCTION ASIN(1).
           IF R <= PIH DISPLAY "UPPER IN" ELSE
               DISPLAY "UPPER OUT" END-IF.
           IF FUNCTION ASIN(1) <= PIH
               DISPLAY "UPPER DIRECT IN" ELSE
               DISPLAY "UPPER DIRECT OUT" END-IF.
           IF R > 1.5707963267
               DISPLAY "UPPER NEAR" ELSE
               DISPLAY "UPPER FAR" END-IF.
           COMPUTE R = FUNCTION ASIN(-1).
           IF R >= - PIH DISPLAY "LOWER IN" ELSE
               DISPLAY "LOWER OUT" END-IF.
           IF FUNCTION ASIN(-1) >= - PIH
               DISPLAY "LOWER DIRECT IN" ELSE
               DISPLAY "LOWER DIRECT OUT" END-IF.
           IF R < -1.5707963267
               DISPLAY "LOWER NEAR" ELSE
               DISPLAY "LOWER FAR" END-IF.
           GOBACK.
       END PROGRAM ASINBNDD.
