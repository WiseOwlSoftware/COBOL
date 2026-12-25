      *>--- conformance-case
      *> id: sort-table-alphanumeric-alphabet-for-national
      *> rules: [SR-14.9.40.3-2, 2014-SR-14.9.36.2-3,
      *>    2002-SR-14.8.36.2-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: sort-table-alphanumeric-alphabet-for-national-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.40.3 SR2 (§2014:14.9.36.2 SR3, §2002:14.8.36.2 SR3),
      *> under ALL FORMATS: "Alphabet-name-2 shall reference an alphabet
      *> that defines a national collating sequence." The statement is
      *> of format 2, the SORT of a table, and A-AN defines an
      *> alphanumeric collating sequence.
      *> Fails if a compiler checks alphabet-name-2 of a file SORT only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRTNFA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET A-AN IS "CBA"
           ALPHABET N-NAT FOR NATIONAL IS N"CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES.
             10 K PIC N.
             10 V PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"A" TO K (1)
           MOVE "1" TO V (1)
           MOVE N"C" TO K (2)
           MOVE "3" TO V (2)
           MOVE N"B" TO K (3)
           MOVE "2" TO V (3)
<<         SORT E ASCENDING KEY K SEQUENCE FOR NATIONAL IS A-AN
           DISPLAY V (1) V (2) V (3)
           STOP RUN.
