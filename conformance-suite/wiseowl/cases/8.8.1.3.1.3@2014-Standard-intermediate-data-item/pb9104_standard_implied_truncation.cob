      *>--- conformance-case
      *> id: pb9104_standard_implied_truncation
      *> rules: [2014-GR-8.8.1.3.1.3.1-1, 2014-GR-8.8.1.3.1.3.4-p1,
      *>    2014-GR-11.9.9.2-2, 2014-GR-14.7.3.2-7]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9104, determination
      *> D-STANDARD-INTERMEDIATE-ROUNDING: with no INTERMEDIATE
      *> ROUNDING clause, INTERMEDIATE ROUNDING IS TRUNCATION is
      *> implied for standard arithmetic. A value moved without the
      *> ROUNDED phrase, or compared, is rounded to 31 digits "as
      *> described for the ROUNDED phrase" (§2014:8.8.1.3.1.3.4), the
      *> sentence of COBOL-2002, so to the nearest value, half away
      *> from zero. The DEFAULT ROUNDED clause applies "to any
      *> explicit ROUNDED phrase that does not include an explicit
      *> MODE phrase" (§2014:11.9.5.2 GR1), and none is written here.
      *> The value is 1...02.5, 32 digits, so each unit shows ...003
      *> and COMPARED UP: UNIT 1 with DEFAULT ROUNDED MODE IS
      *> NEAREST-EVEN, UNIT 2 with TRUNCATION, UNIT 3 without the
      *> clause. A compiler that took the mode from the clause would
      *> show ...002 and COMPARED DOWN in units 1 and 2.
      *> UNIT 4, DEFAULT ROUNDED MODE IS PROHIBITED: without
      *> ROUNDED V is ...003 and there is no size error, for the
      *> clause does not reach it; COMPUTE R ROUNDED takes PROHIBITED
      *> from the clause (§2014:14.7.3.2 GR1), V is not exact in R, so
      *> the size error condition exists and R keeps its value 7
      *> (§2014:14.7.3.2 GR7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9104A.
       OPTIONS.
           ARITHMETIC IS STANDARD
           DEFAULT ROUNDED MODE IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(31) VALUE 1000000000000000000000000000002.
       01  B PIC 9(31) VALUE 1000000000000000000000000000003.
       01  R PIC 9(31) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A + .5
           DISPLAY "MOVED " R
           IF A + .5 = B DISPLAY "COMPARED UP"
           ELSE DISPLAY "COMPARED DOWN".
           CALL "PB9104B"
           CALL "PB9104C"
           CALL "PB9104D"
           STOP RUN.
       END PROGRAM PB9104A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9104B.
       OPTIONS.
           ARITHMETIC IS STANDARD
           DEFAULT ROUNDED MODE IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(31) VALUE 1000000000000000000000000000002.
       01  B PIC 9(31) VALUE 1000000000000000000000000000003.
       01  R PIC 9(31) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A + .5
           DISPLAY "MOVED " R
           IF A + .5 = B DISPLAY "COMPARED UP"
           ELSE DISPLAY "COMPARED DOWN".
       END PROGRAM PB9104B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9104C.
       OPTIONS.
           ARITHMETIC IS STANDARD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(31) VALUE 1000000000000000000000000000002.
       01  B PIC 9(31) VALUE 1000000000000000000000000000003.
       01  R PIC 9(31) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A + .5
           DISPLAY "MOVED " R
           IF A + .5 = B DISPLAY "COMPARED UP"
           ELSE DISPLAY "COMPARED DOWN".
       END PROGRAM PB9104C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9104D.
       OPTIONS.
           ARITHMETIC IS STANDARD
           DEFAULT ROUNDED MODE IS PROHIBITED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(31) VALUE 1000000000000000000000000000002.
       01  H PIC 9V9 VALUE 0.5.
       01  R PIC 9(31) VALUE 7.
       01  R-X REDEFINES R PIC X(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A + H
               ON SIZE ERROR DISPLAY "PROHIBITED SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "PROHIBITED " R-X
           END-COMPUTE
           MOVE 7 TO R
           COMPUTE R ROUNDED = A + H
               ON SIZE ERROR DISPLAY "PROHIBITED ROUNDED SIZE ERROR"
               NOT ON SIZE ERROR DISPLAY "PROHIBITED ROUNDED " R-X
           END-COMPUTE
           IF R = 7 DISPLAY "R UNCHANGED" ELSE DISPLAY "R CHANGED".
       END PROGRAM PB9104D.
