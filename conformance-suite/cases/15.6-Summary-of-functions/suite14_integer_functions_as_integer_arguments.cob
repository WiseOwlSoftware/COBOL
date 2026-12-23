      *>--- conformance-case
      *> id: suite14_integer_functions_as_integer_arguments
      *> rules: [2002-RV-15.5-T22.28, 2014-RV-15.6-T22.33,
      *>    RV-15.6-T21.37, 2002-RV-15.5-T22.34, 2014-RV-15.6-T22.40,
      *>    RV-15.6-T21.44, 2002-RV-15.5-T22.7, 2014-RV-15.6-T22.7,
      *>    RV-15.6-T21.8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:15.6 Table 22 row 33: "Int<br>Num | Greatest algebraic
      *> value that may be represented in argument-1"
      *> §2014:15.6 Table 22 row 40: "Int | Length of argument-1 in
      *> number of character positions or number of boolean positions"
      *> §2014:15.6 Table 22 row 7: "Int | Length of argument-1 in
      *> number of bytes"
      *> Both arguments of MOD shall be integers, so each function is
      *> accepted there only as an integer function: HIGHEST-ALGEBRAIC
      *> of an integer item (999, remainder 99), LENGTH and BYTE-LENGTH
      *> of an alphabetic item of seven characters (remainder 2). A
      *> compiler that types one of them numeric refuses the program,
      *> and one that takes no alphabetic argument does too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WKIDF50.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3).
       01 A7 PIC A(7) VALUE "abcdefg".
       01 R PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION MOD(FUNCTION HIGHEST-ALGEBRAIC(N) 100) TO R
           DISPLAY "HIGHEST=" R
           MOVE FUNCTION MOD(FUNCTION LENGTH(A7) 5) TO R
           DISPLAY "LENGTH=" R
           MOVE FUNCTION MOD(FUNCTION BYTE-LENGTH(A7) 5) TO R
           DISPLAY "BYTES=" R
           STOP RUN.
