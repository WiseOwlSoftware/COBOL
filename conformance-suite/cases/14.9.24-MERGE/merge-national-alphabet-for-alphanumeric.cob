      *>--- conformance-case
      *> id: merge-national-alphabet-for-alphanumeric
      *> rules: [SR-14.9.24.3-5, 2014-SR-14.9.23.2-5,
      *>    2002-SR-14.8.23.2-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: merge-alphabets-by-the-for-phrases-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.24.3 SR5 (§2014:14.9.23.2 SR5, §2002:14.8.23.2
      *> SR5): "Alphabet-name-1 shall reference an alphabet that
      *> defines an alphanumeric collating sequence." The alphabet
      *> of the phrase FOR ALPHANUMERIC is alphabet-name-1, and NN
      *> defines a national collating sequence.
      *> Fails if a compiler checks the names without the FOR phrase
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108MA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS NATIVE
           ALPHABET NN FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m108ma1.dat".
           SELECT F2 ASSIGN TO "m108ma2.dat".
           SELECT FO ASSIGN TO "m108mao.dat".
           SELECT SM ASSIGN TO "m108mas.tmp".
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
<<         MERGE SM ASCENDING R COLLATING SEQUENCE FOR ALPHANUMERIC NN
               USING F1 F2 GIVING FO.
           DISPLAY "OK".
           STOP RUN.
