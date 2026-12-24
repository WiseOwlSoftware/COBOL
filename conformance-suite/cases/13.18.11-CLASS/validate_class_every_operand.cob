*>--- conformance-case
*> id: validate_class_every_operand
*> rules: [FMT-13.18.11.2, GR-13.18.11.4-3, 2002-FMT-13.16.11.1,
*>    2002-GR-13.16.11.3-3, 2014-FMT-13.18.11.1, 2014-GR-13.18.11.3-3]
*> accept: {from: 2002}
*> requires: [A.4.14]
*> source-format: free
*> portable: unverified
*>---
      *> 13.18.11.2: NUMERIC, ALPHABETIC, ALPHABETIC-LOWER, ALPHABETIC-UPPER, class-name-1, with and without IS.
      *> The first record satisfies all five; in the second each item holds one character outside its class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSOPS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HEX IS "0" THRU "9" "A" THRU "F".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 N PIC X(2) CLASS IS NUMERIC.
          05 A PIC X(2) CLASS ALPHABETIC.
          05 L PIC X(2) CLASS IS ALPHABETIC-LOWER.
          05 U PIC X(2) CLASS ALPHABETIC-UPPER.
          05 H PIC X(2) CLASS IS HEX.
       01 ST.
          05 PIC X VALIDATE-STATUS "x" WHEN ERROR
             ON CONTENT FOR N
             VALIDATE-STATUS "." WHEN NO ERROR
             ON CONTENT FOR N.
          05 PIC X VALIDATE-STATUS "x" WHEN ERROR
             ON CONTENT FOR A
             VALIDATE-STATUS "." WHEN NO ERROR
             ON CONTENT FOR A.
          05 PIC X VALIDATE-STATUS "x" WHEN ERROR
             ON CONTENT FOR L
             VALIDATE-STATUS "." WHEN NO ERROR
             ON CONTENT FOR L.
          05 PIC X VALIDATE-STATUS "x" WHEN ERROR
             ON CONTENT FOR U
             VALIDATE-STATUS "." WHEN NO ERROR
             ON CONTENT FOR U.
          05 PIC X VALIDATE-STATUS "x" WHEN ERROR
             ON CONTENT FOR H
             VALIDATE-STATUS "." WHEN NO ERROR
             ON CONTENT FOR H.
       PROCEDURE DIVISION.
           MOVE "12aBabABF0" TO R
           VALIDATE R
           DISPLAY ST
           MOVE "1aa1aBAbFG" TO R
           VALIDATE R
           DISPLAY ST
           STOP RUN.
