      *>--- conformance-case
      *> id: c13r-sign-packed-item-flagged
      *> rules: [2002-SR-13.16.50.2-2, 2014-SR-13.18.52.2-2,
      *>     SR-13.18.52.3-2, 1985-SR-VI.5.12.3-2]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-sign-clause-legal
      *> requires: [A.3-23, A.3-27, A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.52.3 SR2 "The usage of an elementary item for which
      *> the SIGN clause is specified shall be display or national."
      *> B has usage packed-decimal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSG06.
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
           05 F-N PIC S9(4) SIGN IS LEADING SEPARATE.
       FD  P REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  N PIC S9(3) SIGN IS LEADING.
       01  X PIC X(3).
       01  E PIC +999.
<<     01  B PIC S9(3) USAGE PACKED-DECIMAL SIGN LEADING.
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
