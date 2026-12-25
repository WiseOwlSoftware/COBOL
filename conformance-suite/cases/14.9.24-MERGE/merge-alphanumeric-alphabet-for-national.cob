      *>--- conformance-case
      *> id: merge-alphanumeric-alphabet-for-national
      *> rules: [SR-14.9.24.3-6, 2014-SR-14.9.23.2-6,
      *>    2002-SR-14.8.23.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge-alphabets-by-the-for-phrases-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR6 (§2014:14.9.23.2 SR6, §2002:14.8.23.2
      *> SR6): "Alphabet-name-2 shall reference an alphabet that
      *> defines a national collating sequence." The alphabet of the
      *> phrase FOR NATIONAL is alphabet-name-2, and AA defines an
      *> alphanumeric collating sequence.
      *> Fails if a compiler checks the names without the FOR phrase
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108MB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS NATIVE
           ALPHABET NN FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m108mb1.dat".
           SELECT F2 ASSIGN TO "m108mb2.dat".
           SELECT FO ASSIGN TO "m108mbo.dat".
           SELECT SM ASSIGN TO "m108mbs.tmp".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  F1-REC PIC X(5).
       FD  F2.
       01  F2-REC PIC X(5).
       FD  FO.
       01  FO-REC PIC X(5).
       SD  SM.
       01  R PIC 9(5).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F1 F2.
           CLOSE F1 F2.
<<         MERGE SM ASCENDING R COLLATING SEQUENCE FOR NATIONAL AA
               USING F1 F2 GIVING FO.
           DISPLAY "OK".
           STOP RUN.
