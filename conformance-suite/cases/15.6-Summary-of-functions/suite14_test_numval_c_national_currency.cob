      *>--- conformance-case
      *> id: suite14_test_numval_c_national_currency
      *> rules: [2014-RV-15.6-T22.81, RV-15.6-T21.88]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.6 Table 22 row 81: "0 if argument-1 conforms to the
      *> requirements of the NUMVAL-C function; otherwise, identifies
      *> the character position in error. Argument-2 specifies either a
      *> currency sign"
      *> Both arguments are national. With EUR as the currency string
      *> argument-1 conforms and the result is 0; with USD its first
      *> character is in error. A compiler that takes no national
      *> currency string refuses the program, and one that ignores it
      *> prints another number.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WKFC3VQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC N(8) VALUE N"EUR12.50".
       01 C PIC N(3) VALUE N"EUR".
       01 D PIC N(3) VALUE N"USD".
       01 R PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION TEST-NUMVAL-C(V C) TO R
           DISPLAY "SAME=" R
           MOVE FUNCTION TEST-NUMVAL-C(V D) TO R
           DISPLAY "OTHER=" R
           STOP RUN.
