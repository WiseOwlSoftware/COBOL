      *>--- conformance-case
      *> id: sort-file-alphanumeric-alphabet-for-national
      *> rules: [SR-14.9.40.3-2, 2014-SR-14.9.36.2-3,
      *>    2002-SR-14.8.36.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort-file-alphanumeric-alphabet-for-national-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR2 (§2014:14.9.36.2 SR3, §2002:14.8.36.2
      *> SR3): "Alphabet-name-2 shall reference an alphabet that
      *> defines a national collating sequence." The alphabet of the
      *> phrase FOR NATIONAL is alphabet-name-2, and AA defines an
      *> alphanumeric collating sequence. The statement is a sort of
      *> a file.
      *> Fails if a compiler checks the phrase in the sort of a
      *> table only, or the names without the FOR phrase only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M108SA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AA IS NATIVE
           ALPHABET NN FOR NATIONAL IS NATIVE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "m108sa1.dat".
           SELECT F2 ASSIGN TO "m108sa2.dat".
           SELECT FO ASSIGN TO "m108sao.dat".
           SELECT SM ASSIGN TO "m108sas.tmp".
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
<<         SORT SM ASCENDING R COLLATING SEQUENCE FOR NATIONAL AA
               USING F1 F2 GIVING FO.
           DISPLAY "OK".
           STOP RUN.
