      *>--- conformance-case
      *> id: pb7714_truncation_is_not_the_default_rounded_mode
      *> rules: [GR-14.7.4.3-1, 2014-GR-8.8.1.3.1.3.4-3,
      *>    2014-GR-8.8.1.3.1.3.4-p1, 2014-GR-11.9.9.2-2,
      *>    2014-FMT-11.9.5.1, 2014-GR-8.8.1.3.1.3.4-1,
      *>    2014-GR-14.7.3.2-1, 2014-GR-11.9.5.2-1,
      *>    2014-GR-14.7.3.2-7]
      *> accept: [2014]
      *> requires: [A.3-9, A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Determination D-STANDARD-INTERMEDIATE-ROUNDING. The 31-digit
      *> rounding of a standard intermediate data item under
      *> INTERMEDIATE ROUNDING IS TRUNCATION "shall occur as described
      *> for the ROUNDED phrase" (§2014:8.8.1.3.1.3.4), which is half
      *> away from zero. The DEFAULT ROUNDED clause applies "to any
      *> explicit ROUNDED phrase that does not include an explicit
      *> MODE phrase" (§2014:11.9.5.2 GR1), so it does not change it.
      *> V = 1000000000000000000000000000002.5 has 32 digits, a tie at
      *> the 31st. Without ROUNDED V is ...003 and V + 1 is ...004 in
      *> both units, and V is not equal to ...002.
      *> The ROUNDED line has the phrase, so no 31-digit rounding, and
      *> takes the clause (§2014:14.7.3.2 GR1): ...002 under
      *> NEAREST-EVEN and under TRUNCATION.
      *> PB7714DP, DEFAULT ROUNDED MODE IS PROHIBITED: without
      *> ROUNDED V is ...003 and there is no size error, for the
      *> clause does not reach it; COMPUTE R ROUNDED takes PROHIBITED
      *> from the clause (§2014:14.7.3.2 GR1), V is not exact in R, so
      *> the size error condition exists and R keeps its value 7
      *> (§2014:14.7.3.2 GR7).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7714DE.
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
           COMPUTE R ROUNDED = A + 0.5
           DISPLAY "EVEN ROUNDED " R-X
           IF A + 0.5 = A DISPLAY "EVEN EQUAL"
           ELSE DISPLAY "EVEN NOT EQUAL" END-IF
           CALL "PB7714DT"
           CALL "PB7714DP"
           STOP RUN.
       END PROGRAM PB7714DE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7714DT.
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
           COMPUTE R ROUNDED = A + 0.5
           DISPLAY "TRUNC ROUNDED " R-X
           IF A + 0.5 = A DISPLAY "TRUNC EQUAL"
           ELSE DISPLAY "TRUNC NOT EQUAL" END-IF
           GOBACK.
       END PROGRAM PB7714DT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7714DP.
       OPTIONS.
           ARITHMETIC IS STANDARD
           DEFAULT ROUNDED MODE IS PROHIBITED
           INTERMEDIATE ROUNDING IS TRUNCATION.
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
       END PROGRAM PB7714DP.
