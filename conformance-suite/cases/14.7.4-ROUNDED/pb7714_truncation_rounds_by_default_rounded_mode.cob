      *>--- conformance-case
      *> id: pb7714_truncation_rounds_by_default_rounded_mode
      *> rules: [GR-14.7.4.3-1, 2014-GR-8.8.1.3.1.3.4-3,
      *>    2014-GR-8.8.1.3.1.3.4-p1, 2014-GR-11.9.9.2-2,
      *>    2014-FMT-11.9.5.1, 2014-GR-8.8.1.3.1.3.4-1,
      *>    2014-GR-14.7.3.2-1]
      *> accept: [2014]
      *> requires: [A.3-9, A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> The 31-digit rounding of a standard intermediate data item
      *> under INTERMEDIATE ROUNDING IS TRUNCATION "shall occur as
      *> described for the ROUNDED phrase" (§2014:8.8.1.3.1.3.4), and
      *> "If the MODE phrase is not specified, the form of rounding is
      *> as described in 11.9.5, DEFAULT ROUNDED clause" (§2014:14.7.3.2
      *> GR1). V = 1000000000000000000000000000002.5 has 32 digits, a
      *> tie at the 31st. PB7713DE: DEFAULT ROUNDED MODE IS NEAREST-EVEN
      *> takes it to ...002, and ...003.5 to ...004. PB7713DN: no
      *> DEFAULT ROUNDED clause implies NEAREST-AWAY-FROM-ZERO
      *> (§2014:11.9.5.2 GR2), ...003 and ...004. PB7713DT: DEFAULT
      *> ROUNDED MODE IS TRUNCATION, ...002 and ...003.
      *> The relation rounds each side by the same rule (situation 1):
      *> V + 0 = ...002 is true under NEAREST-EVEN alone and TRUNCATION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7713DE.
       OPTIONS.
           ARITHMETIC IS STANDARD
           DEFAULT ROUNDED MODE IS NEAREST-EVEN
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(31) VALUE 1000000000000000000000000000002.
       01  R PIC 9(31).
       01  R-X REDEFINES R PIC X(31).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = A + 0.5
           DISPLAY "EVEN " R-X
           COMPUTE R = A + 1.5
           DISPLAY "EVEN " R-X
           IF A + 0.5 = A DISPLAY "EVEN EQUAL"
           ELSE DISPLAY "EVEN NOT EQUAL" END-IF
           CALL "PB7713DN"
           CALL "PB7713DT"
           STOP RUN.
       END PROGRAM PB7713DE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7713DN.
       OPTIONS.
           ARITHMETIC IS STANDARD
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(31) VALUE 1000000000000000000000000000002.
       01  R PIC 9(31).
       01  R-X REDEFINES R PIC X(31).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = A + 0.5
           DISPLAY "NONE " R-X
           COMPUTE R = A + 1.5
           DISPLAY "NONE " R-X
           IF A + 0.5 = A DISPLAY "NONE EQUAL"
           ELSE DISPLAY "NONE NOT EQUAL" END-IF
           GOBACK.
       END PROGRAM PB7713DN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7713DT.
       OPTIONS.
           ARITHMETIC IS STANDARD
           DEFAULT ROUNDED MODE IS TRUNCATION
           INTERMEDIATE ROUNDING IS TRUNCATION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9(31) VALUE 1000000000000000000000000000002.
       01  R PIC 9(31).
       01  R-X REDEFINES R PIC X(31).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = A + 0.5
           DISPLAY "TRUNC " R-X
           COMPUTE R = A + 1.5
           DISPLAY "TRUNC " R-X
           IF A + 0.5 = A DISPLAY "TRUNC EQUAL"
           ELSE DISPLAY "TRUNC NOT EQUAL" END-IF
           GOBACK.
       END PROGRAM PB7713DT.
