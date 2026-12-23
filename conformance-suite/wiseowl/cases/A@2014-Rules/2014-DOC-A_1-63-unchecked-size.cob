      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-size
      *> rules: [2002-DOC-B.1-51, 2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-SIZE-OVERFLOW, EC-SIZE-UNDERFLOW with a floating-point
      *>   operand: a floating-point receiver holds an infinity or 0, a
      *>   fixed-point receiver 0.
      *> EC-SIZE-ZERO-DIVIDE, EC-SIZE-EXPONENTIATION in a statement with
      *>   NOT ON SIZE ERROR alone: the receiver keeps its value, the
      *>   phrase is not executed and the program goes on.
      *> EC-SIZE-TRUNCATION: low-order digits, the low-order bits of a
      *>   native binary item, and the largest finite value of a
      *>   floating-point item, or an infinity with ROUNDED, which
      *>   rounds to the nearest.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63A5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D FLOAT-LONG VALUE 1.0E+200.
       01 S FLOAT-LONG VALUE 1.0E-200.
       01 R FLOAT-LONG VALUE 5.
       01 F FLOAT-SHORT VALUE 1.
       01 N PIC 99 VALUE 7.
       01 Z PIC 9 VALUE 0.
       01 E PIC ZZ9.9.
       01 B BINARY-CHAR VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = D * D.
           IF R > 1.7E+308 AND R = R + 1.0E+308
               DISPLAY "OVERFLOW INFINITY".
           COMPUTE N = D * D.
           DISPLAY "OVERFLOW FIXED " N.
           COMPUTE R = S * S.
           IF R = 0 DISPLAY "UNDERFLOW ZERO".
           MOVE 7 TO N.
           DIVIDE 5 BY Z GIVING N
               NOT ON SIZE ERROR DISPLAY "NOT EXECUTED"
           END-DIVIDE.
           DISPLAY "ZERO-DIVIDE " N.
           COMPUTE N = Z ** 0
               NOT ON SIZE ERROR DISPLAY "NOT EXECUTED"
           END-COMPUTE.
           DISPLAY "EXPONENTIATION " N.
           COMPUTE E = 1234.5.
           COMPUTE N = 1234.
           COMPUTE B = 300.
           DISPLAY "TRUNCATION " N " " E " " B.
           COMPUTE F = D.
           IF F > 3.4E+38 AND F < 3.5E+38
               DISPLAY "TRUNCATION FLOAT-SHORT".
           COMPUTE F ROUNDED = D.
           IF F > 1.0E+100 DISPLAY "ROUNDED INFINITY".
           DISPLAY "END".
           STOP RUN.
