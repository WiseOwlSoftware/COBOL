      *>--- conformance-case
      *> id: pb8254_native_binary_keeps_low_order_bits
      *> rules: [GR-14.7.5-L3.4, DOC-A.1-70, 2014-DOC-A.1-63]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB8254. With size error checking off a native binary
      *> receiver (COMP-5) holds the low-order bits of a result that it
      *> cannot hold, of any size (DOC-A.1-70), and a PICTURE-bounded
      *> receiver holds the low-order digits. X is 2 to the power 127
      *> less 1, so X * 2 has the low-order bits of -2 in 4, 8 and 16
      *> bytes. The last line is the control: with the SIZE ERROR
      *> phrase the receiver is unchanged.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8254BI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC S9(31) COMP-5.
       01 M PIC S9(31) COMP-5.
       01 Q PIC S9(31) COMP-5.
       01 U PIC 9(31) COMP-5.
       01 L PIC S9(18) COMP-5.
       01 I PIC S9(9) COMP-5.
       01 P PIC S9(9) COMP.
       01 F FLOAT-LONG.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (X) TO X.
           MOVE FUNCTION LOWEST-ALGEBRAIC (M) TO M.
           COMPUTE Q = X + 1.
           DISPLAY "X+1  16 " Q.
           COMPUTE L = X + 1.
           DISPLAY "X+1  8  " L.
           COMPUTE I = X + 1.
           DISPLAY "X+1  4  " I.
           COMPUTE U = X + 1.
           DISPLAY "X+1  U  " U.
           COMPUTE Q = X * 2.
           DISPLAY "X*2  16 " Q.
           COMPUTE L = X * 2.
           DISPLAY "X*2  8  " L.
           COMPUTE I = X * 2.
           DISPLAY "X*2  4  " I.
           COMPUTE U = X * 2.
           DISPLAY "X*2  U  " U.
           COMPUTE Q = X * 3.
           DISPLAY "X*3  16 " Q.
           COMPUTE L = X * 3.
           DISPLAY "X*3  8  " L.
           COMPUTE I = X * 3.
           DISPLAY "X*3  4  " I.
           COMPUTE U = X * 3.
           DISPLAY "X*3  U  " U.
           COMPUTE Q = - X * 3.
           DISPLAY "-X*3 16 " Q.
           COMPUTE L = - X * 3.
           DISPLAY "-X*3 8  " L.
           COMPUTE I = - X * 3.
           DISPLAY "-X*3 4  " I.
           COMPUTE Q = 10 ** 39 + 5.
           DISPLAY "P39  16 " Q.
           COMPUTE L = 10 ** 39 + 5.
           DISPLAY "P39  8  " L.
           COMPUTE I = 10 ** 39 + 5.
           DISPLAY "P39  4  " I.
           COMPUTE U = 10 ** 39 + 5.
           DISPLAY "P39  U  " U.
           COMPUTE Q = X * X * X.
           DISPLAY "CUBE 16 " Q.
           COMPUTE L = X * X * X.
           DISPLAY "CUBE 8  " L.
           COMPUTE I = X * X * X.
           DISPLAY "CUBE 4  " I.
           COMPUTE U = X * X * X.
           DISPLAY "CUBE U  " U.
           COMPUTE Q = X * X * 9 / X.
           DISPLAY "QUOT 16 " Q.
           COMPUTE L = X * X * 9 / X.
           DISPLAY "QUOT 8  " L.
           COMPUTE I = X * X * 9 / X.
           DISPLAY "QUOT 4  " I.
           COMPUTE U = X * X * 9 / X.
           DISPLAY "QUOT U  " U.
           MOVE FUNCTION ABS (M) TO L.
           DISPLAY "MOVE 8  " L.
           MOVE 1.0E+40 TO F.
           COMPUTE L = F.
           DISPLAY "FLT  8  " L.
           COMPUTE Q = F.
           DISPLAY "FLT  16 " Q.
           COMPUTE P = X * 3.
           DISPLAY "DIGITS  " P.
           MOVE 7 TO L.
           COMPUTE L = X * 2 ON SIZE ERROR
             DISPLAY "PHRASE  " L.
           STOP RUN.
