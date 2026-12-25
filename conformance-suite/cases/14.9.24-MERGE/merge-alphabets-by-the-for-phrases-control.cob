      *>--- conformance-case
      *> id: merge-alphabets-by-the-for-phrases-control
      *> rules: [SR-14.9.24.3-5, 2014-SR-14.9.23.2-5,
      *>    2002-SR-14.8.23.2-5, SR-14.9.24.3-6, 2014-SR-14.9.23.2-6,
      *>    2002-SR-14.8.23.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of merge-national-alphabet-for-alphanumeric and
      *> of merge-alphanumeric-alphabet-for-national: each phrase
      *> names an alphabet of its class.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108MC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS NATIVE
           ALPHABET NN FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m108mc1.dat".
           SELECT F2 ASSIGN TO "m108mc2.dat".
           SELECT FO ASSIGN TO "m108mco.dat".
           SELECT SM ASSIGN TO "m108mcs.tmp".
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
           MERGE SM ASCENDING R COLLATING SEQUENCE FOR ALPHANUMERIC AA
               USING F1 F2 GIVING FO.
           MERGE SM ASCENDING R COLLATING SEQUENCE FOR NATIONAL NN
               USING F1 F2 GIVING FO.
           DISPLAY "OK".
           STOP RUN.
