      *>--- conformance-case
      *> id: 2014-SR-14_9_36_2-2
      *> rules: [2014-SR-14.9.36.2-2, 2002-SR-14.8.36.2-2,
      *>    SR-14.9.40.3-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_36_2-2-control
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.2 SR2, under ALL FORMATS: "Alphabet-name-1 shall
      *> reference an alphabet that defines an alphanumeric collating
      *> sequence." The statement is of format 2, the SORT of a table,
      *> and the one alphabet-name after IS is alphabet-name-1. N-NAT is
      *> FOR NATIONAL. §2002:14.8.36.2 SR2 and §2023:14.9.40.3 SR1 are
      *> the same rule.
      *> Fails if a compiler checks the alphabet of a file SORT only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SR2TBL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET N-NAT FOR NATIONAL IS NATIVE
           ALPHABET A-AN IS "CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 3.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO E (1)
           MOVE "C" TO E (2)
           MOVE "B" TO E (3)
<<         SORT E ON ASCENDING KEY E COLLATING SEQUENCE IS N-NAT
           DISPLAY "T=" T
           STOP RUN.
