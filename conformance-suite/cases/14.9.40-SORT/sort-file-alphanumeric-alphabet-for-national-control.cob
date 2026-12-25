      *>--- conformance-case
      *> id: sort-file-alphanumeric-alphabet-for-national-control
      *> rules: [SR-14.9.40.3-2, 2014-SR-14.9.36.2-3,
      *>    2002-SR-14.8.36.2-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> sort-file-alphanumeric-alphabet-for-national: the alphabet
      *> defines a national collating sequence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108SB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS NATIVE
           ALPHABET NN FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m108sb1.dat".
           SELECT F2 ASSIGN TO "m108sb2.dat".
           SELECT FO ASSIGN TO "m108sbo.dat".
           SELECT SM ASSIGN TO "m108sbs.tmp".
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
           SORT SM ASCENDING R COLLATING SEQUENCE FOR NATIONAL NN
               USING F1 F2 GIVING FO.
           DISPLAY "OK".
           STOP RUN.
