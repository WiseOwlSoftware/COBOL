      *>--- conformance-case
      *> id: 2014-DOC-A_1-63-unchecked-not-finite
      *> rules: [2014-DOC-A.1-63, DOC-A.1-70]
      *> accept: {from: 2014}
      *> requires: [A.3-22]
      *> source-format: fixed
      *>---
      *> §2014:14.6.12.1.2 rule 5: with checking off, whether execution
      *> goes on and what the receiving operands hold are the
      *> implementor's. docs/conformance section 3, D-FATAL-UNCHECKED,
      *> states it, and the lines below are what it states.
      *> EC-DATA-NOT-FINITE. A fixed-point receiver, edited or not, of
      *>   an infinity or a NaN holds 0; a floating-point receiver takes
      *>   the infinity.
      *> An infinity is greater than every finite value and equal to
      *>   itself. A NaN is not equal to a value, nor greater, nor less.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A63A8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 I FLOAT-BINARY-64.
       01 Q FLOAT-BINARY-64.
       01 L FLOAT-LONG.
       01 S FLOAT-BINARY-32.
       01 N PIC S9(3) VALUE 7.
       01 B BINARY-LONG VALUE 7.
       01 P PIC S9(3)V99 COMP-3 VALUE 7.
       01 E PIC ZZ9.9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1.0E+300 TO I.
           COMPUTE I = I * I.
           COMPUTE Q = I - I.
           MOVE I TO N B P E.
           DISPLAY "INFINITY " N " " B " " P " [" E "]".
           MOVE 7 TO N B P E.
           MOVE Q TO N B P E.
           DISPLAY "NAN " N " " B " " P " [" E "]".
           MOVE I TO L S.
           IF L > 1.0E+308 AND S > 1.0E+308
               DISPLAY "FLOATING INFINITY".
           IF I > 1.0E+308 AND I = L DISPLAY "GREATER AND EQUAL".
           IF Q NOT = 5 DISPLAY "NAN NOT EQUAL".
           IF Q > 5 OR Q < 5 DISPLAY "NAN ORDERED"
           ELSE DISPLAY "NAN NOT ORDERED".
           STOP RUN.
