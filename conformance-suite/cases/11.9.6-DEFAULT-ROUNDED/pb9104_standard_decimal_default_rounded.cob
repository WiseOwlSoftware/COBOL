      *>--- conformance-case
      *> id: pb9104_standard_decimal_default_rounded
      *> rules: [GR-11.9.6.3-1, GR-11.9.11.2-3, 2014-GR-11.9.5.2-1,
      *>    2014-GR-11.9.9.2-4]
      *> accept: {from: 2014}
      *> requires: [A.3-1, A.3-3, A.3-9, A.3-10]
      *> source-format: fixed
      *>---
      *> kb/Work PB9104. The DEFAULT ROUNDED clause applies "to any
      *> explicit ROUNDED phrase that does not include an explicit
      *> MODE phrase" (§2023:11.9.6.3 GR1), so under STANDARD-DECIMAL
      *> it changes the ROUNDED line and no other. V = A + .5.
      *> MOVED: no ROUNDED, so truncated: ...002. ROUNDED: V is a tie,
      *> ...002 under NEAREST-EVEN (unit 1), ...003 without the clause
      *> (unit 2, NEAREST-AWAY-FROM-ZERO).
      *> TIE: A + .0005 has 35 digits, a tie at the 34th. With no
      *> INTERMEDIATE ROUNDING clause NEAREST-AWAY-FROM-ZERO is
      *> implied (§2023:11.9.11.2 GR3a): A + .001, so TIE UP in both
      *> units; a compiler that took NEAREST-EVEN from the clause
      *> would show TIE DOWN in unit 1.
      *> INTEGER and SUM: V has 32 digits and is held exactly, so the
      *> argument and the sum are not rounded: ...002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9104D.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL
           DEFAULT ROUNDED MODE IS NEAREST-EVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(31) VALUE 1000000000000000000000000000002.
       01  R PIC 9(31) VALUE 0.
       01  R-X REDEFINES R PIC X(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A + .5
           DISPLAY "MOVED   " R-X
           COMPUTE R ROUNDED = A + .5
           DISPLAY "ROUNDED " R-X
           IF A + .0005 = A + .001 DISPLAY "TIE UP"
           ELSE DISPLAY "TIE DOWN" END-IF
           COMPUTE R = FUNCTION INTEGER (A + .5)
           DISPLAY "INTEGER " R-X
           COMPUTE R = FUNCTION SUM (A, .5)
           DISPLAY "SUM     " R-X
           CALL "PB9104E"
           STOP RUN.
       END PROGRAM PB9104D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9104E.
       OPTIONS.
           ARITHMETIC IS STANDARD-DECIMAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(31) VALUE 1000000000000000000000000000002.
       01  R PIC 9(31) VALUE 0.
       01  R-X REDEFINES R PIC X(31).
       PROCEDURE DIVISION.
       MAIN-PARA.
           COMPUTE R = A + .5
           DISPLAY "MOVED   " R-X
           COMPUTE R ROUNDED = A + .5
           DISPLAY "ROUNDED " R-X
           IF A + .0005 = A + .001 DISPLAY "TIE UP"
           ELSE DISPLAY "TIE DOWN" END-IF
           COMPUTE R = FUNCTION INTEGER (A + .5)
           DISPLAY "INTEGER " R-X
           COMPUTE R = FUNCTION SUM (A, .5)
           DISPLAY "SUM     " R-X
           GOBACK.
       END PROGRAM PB9104E.
