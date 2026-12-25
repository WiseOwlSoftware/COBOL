      *>--- conformance-case
      *> id: c13r-sign-clause-legal
      *> rules: [2002-SR-13.16.50.2-1, 2014-SR-13.18.52.2-1,
      *>     SR-13.18.52.3-1, 2002-SR-13.16.50.2-2,
      *>     2014-SR-13.18.52.2-2, SR-13.18.52.3-2,
      *>     2002-SR-13.16.50.2-3, 2014-SR-13.18.52.2-3,
      *>     SR-13.18.52.3-3, 1985-SR-VI.5.12.3-1,
      *>     1985-SR-XIII.3.17.3-1, 1985-SR-VI.5.12.3-2,
      *>     1985-SR-VI.5.12.3-3, 1985-SR-XIII.3.17.3-3]
      *> accept: {from: 85}
      *> requires: [A.3-27, A.4.11]
      *> source-format: fixed
      *>---
      *> The nearest legal forms of the SIGN clause syntax rules whose
      *> violations are the flagged tests c13r-sign-*: each of those is
      *> this program with one entry changed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSGNL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL1 IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "c13rsign1.dat".
           SELECT P ASSIGN TO "c13rsign2.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  F CODE-SET IS AL1.
       01  F-REC.
           05 F-A PIC S9(4) SIGN LEADING SEPARATE.
           05 F-N PIC S9(4) SIGN IS LEADING SEPARATE.
       FD  P REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC S9(3) SIGN IS LEADING.
       01  X PIC X(3).
       01  E PIC +999.
       01  B PIC S9(3) USAGE DISPLAY SIGN LEADING.
       01  G USAGE DISPLAY.
           05 G1 PIC S9(3) SIGN TRAILING.
       01  K SIGN IS LEADING.
           05 K1 PIC S9(3).
       REPORT SECTION.
       RD  R1.
       01  D1 TYPE DE LINE PLUS 1.
           03 COLUMN 1 PIC S9(3) SIGN LEADING SEPARATE VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
