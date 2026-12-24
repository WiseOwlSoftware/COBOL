      *>--- conformance-case
      *> id: pb9104_standard_implied_truncation
      *> rules: [2014-GR-8.8.1.3.1.3.1-1, 2014-GR-8.8.1.3.1.3.4-p1,
      *>    2014-GR-11.9.9.2-2]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB9104, determination
      *> D-STANDARD-INTERMEDIATE-ROUNDING: with no INTERMEDIATE
      *> ROUNDING clause, INTERMEDIATE ROUNDING IS TRUNCATION is
      *> implied for standard arithmetic. Then a value moved without
      *> the ROUNDED phrase, or compared, is rounded to 31 digits "as
      *> described for the ROUNDED phrase" (§2014:8.8.1.3.1.3.4), so
      *> by the DEFAULT ROUNDED MODE clause (§2014:14.7.3.2 GR1).
      *> The value is 1...02.5, 32 digits.
      *> UNIT 1, NEAREST-EVEN: down to ...002. UNIT 2, TRUNCATION:
      *> ...002. UNIT 3, no DEFAULT ROUNDED clause:
      *> NEAREST-AWAY-FROM-ZERO (§2014:11.9.5.2 GR2), so up to
      *> ...003.
      *> If NEAREST-AWAY-FROM-ZERO were implied, units 1 and 2 would
      *> show ...003 and COMPARED UP.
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
