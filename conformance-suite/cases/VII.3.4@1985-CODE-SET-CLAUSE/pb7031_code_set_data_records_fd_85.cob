      *>--- conformance-case
      *> id: pb7031_code_set_data_records_fd_85
      *> rules: [1985-GR-VII.3.4.4-2, 1985-SR-VII.3.4.3-2,
      *>     1985-SR-VII.3.5.3-1, 1985-SR-VII.3.2.3-1,
      *>     1985-SR-VII.3.2.3-3]
      *> accept: [85]
      *> requires: [A.3-27]
      *> source-format: fixed
      *>---
      *> §1985:VII.3.4.4 GR2, §1985:VII.3.4.3 SR2, §1985:VII.3.5.3 SR1
      *> and §1985:VII.3.2.3 SR1, SR3 (THE CODE-SET, DATA RECORDS AND
      *> FILE DESCRIPTION CLAUSES), the legal forms.
      *>   VII.3.2.3 SR1: each FD precedes its file-name; SR3: record
      *>   description entries follow each FD (R-ONE and R-TWO for F,
      *>   G-REC for G).
      *>   VII.3.5.3 SR1: each name in DATA RECORDS ARE is the name of an
      *>   01 level record description of the file (R-ONE, R-TWO).
      *>   VII.3.4.3 SR2: the CODE-SET clause references the alphabet
      *>   ALPHA-STD, which is defined by the STANDARD-1 phrase and so
      *>   specifies no literal phrase.
      *>   VII.3.4.4 GR2: without a CODE-SET clause (file G) the native
      *>   character set is assumed for the external data.
      *> Each file is written with the characters HELLO123, which every
      *> character set the program names has, and read back: the data
      *> read is the data written whatever the external code, so both
      *> files return HELLO123.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7031J.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET ALPHA-STD IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb7031j-f.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT G ASSIGN TO "pb7031j-g.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           DATA RECORDS ARE R-ONE R-TWO
           CODE-SET IS ALPHA-STD.
       01  R-ONE PIC X(8).
       01  R-TWO PIC X(8).
       FD  G.
       01  G-REC PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT F G.
           MOVE "HELLO123" TO R-ONE.
           WRITE R-ONE.
           MOVE "HELLO123" TO G-REC.
           WRITE G-REC.
           CLOSE F G.
           OPEN INPUT F G.
           READ F AT END DISPLAY "F EMPTY".
           DISPLAY "F " R-ONE.
           READ G AT END DISPLAY "G EMPTY".
           DISPLAY "G " G-REC.
           CLOSE F G.
           STOP RUN.
