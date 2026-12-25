      *>--- conformance-case
      *> id: pb7714_truncation_rounds_as_rounded_does
      *> rules: [2014-GR-8.8.1.3.1.3.4-3, 2014-GR-8.8.1.3.1.3.4-p1,
      *>    2014-GR-11.9.9.2-2, 2014-GR-8.8.1.3.1.3.4-1,
      *>    2014-GR-8.8.4.1.1.3-p3]
      *> accept: [2014]
      *> requires: [A.3-10, arithmetic-standard-2002]
      *> source-format: fixed
      *>---
      *> The 31-digit rounding of a standard intermediate data item
      *> under INTERMEDIATE ROUNDING IS TRUNCATION "shall occur as
      *> described for the ROUNDED phrase" (§2014:8.8.1.3.1.3.4): to
      *> the nearest value, half away from zero, and not cut.
      *> V = 1000000000000000000000000000002.5 has 32 digits, a tie at
      *> the 31st: moved without ROUNDED it is ...003, and ...003.5 is
      *> ...004 (situation 3). The relation rounds it by the same rule
      *> (situation 1), so V is not equal to ...002. A compiler that
      *> truncated would show ...002, ...003 and EQUAL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7714DN.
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
           STOP RUN.
       END PROGRAM PB7714DN.
