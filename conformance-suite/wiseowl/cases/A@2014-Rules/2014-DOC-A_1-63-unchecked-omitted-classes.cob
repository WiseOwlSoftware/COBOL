      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-omitted-classes
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-PROGRAM-ARG-OMITTED, by the class of the parameter: spaces
      *>   for a national and an edited item, zeros for a boolean, a
      *>   numeric and a floating-point item, NULL for a pointer. A
      *>   store is kept during the activation, and the parameter stays
      *>   omitted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63B3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "D14A63C3" AS NESTED USING OMITTED OMITTED
               OMITTED OMITTED OMITTED OMITTED.
           DISPLAY "BACK".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63C3.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC N(2) USAGE NATIONAL.
       01 B PIC 1(4) USAGE BIT.
       01 G.
          05 GD PIC 9(2).
          05 GX PIC X.
       01 P POINTER.
       01 E PIC ZZ9.
       01 F FLOAT-LONG.
       PROCEDURE DIVISION USING OPTIONAL A OPTIONAL B OPTIONAL G
           OPTIONAL P OPTIONAL E OPTIONAL F.
       S-P.
           DISPLAY "[" A "] [" B "] [" E "]".
           IF F = 0 DISPLAY "FLOAT ZERO".
           DISPLAY "GROUP " GD " [" GX "]".
           IF P = NULL DISPLAY "NULL".
           MOVE 12 TO GD.
           DISPLAY "STORE " GD.
           IF G IS OMITTED DISPLAY "STILL OMITTED".
           GOBACK.
       END PROGRAM D14A63C3.
       END PROGRAM D14A63B3.
