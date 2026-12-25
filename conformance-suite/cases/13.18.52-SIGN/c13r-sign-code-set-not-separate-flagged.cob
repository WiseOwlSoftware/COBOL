      *>--- conformance-case
      *> id: c13r-sign-code-set-not-separate-flagged
      *> rules: [2002-SR-13.16.50.2-3, 2014-SR-13.18.52.2-3,
      *>     SR-13.18.52.3-3, 1985-SR-VI.5.12.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: c13r-sign-clause-legal
      *> requires: [A.3-27, A.4.11]
      *> source-format: fixed
      *>---
      *> F-A complies; the rule is for "any" signed item of the record,
      *> so F-N is refused although another item complies.
      *> §2023:13.18.52.3 SR3 "If the CODE-SET clause is specified in a
      *> file description entry, any signed numeric data description
      *> entries associated with that file description entry shall be
      *> described with the SIGN IS SEPARATE clause."
      *> F-N is a signed numeric item of a CODE-SET file whose SIGN
      *> clause has no SEPARATE phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C13RSG08.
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
<<         05 F-N PIC S9(4) SIGN IS LEADING.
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
