      *>--- conformance-case
      *> id: 2014-GR-14_9_36_3-16
      *> rules: [2014-GR-14.9.36.3-16]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:14.9.36.3 GR16 a): a record shorter than the fixed
      *> record of the GIVING file is filled "with national space
      *> characters" when the one record description "associated with
      *> the file referenced by file-name-2", the USING file, is "an
      *> elementary data item of usage national and of category
      *> numeric". The descriptions of the two GIVING files are such
      *> items too, numeric-edited (GE) and boolean (GB).
      *> The sort record of one national character, 1, is written to
      *> both files and read back as three national characters. They
      *> are the characters a MOVE of N"1" gives an item of the same
      *> length, whose national spaces the MOVE rules supply; the
      *> alphanumeric spaces of c) are other characters.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GR16N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SW ASSIGN TO "SW.TMP".
           SELECT U ASSIGN TO "U.DAT".
           SELECT GE ASSIGN TO "GE.DAT".
           SELECT GB ASSIGN TO "GB.DAT".
           SELECT BE ASSIGN TO "GE.DAT".
           SELECT BB ASSIGN TO "GB.DAT".
       DATA DIVISION.
       FILE SECTION.
       SD SW RECORD IS VARYING IN SIZE.
       01 SL PIC N(3).
       01 SS PIC 9 USAGE NATIONAL.
       FD U.
       01 UR PIC 9 USAGE NATIONAL.
       FD GE.
       01 GER PIC ZZ9 USAGE NATIONAL.
       FD GB.
       01 GBR PIC 1(3) USAGE NATIONAL.
       FD BE.
       01 BER PIC N(3).
       FD BB.
       01 BBR PIC N(3).
       WORKING-STORAGE SECTION.
       01 FILLED PIC N(3).
       01 GOT PIC N(3).
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"1" TO FILLED
           OPEN OUTPUT U
           MOVE 1 TO UR
           WRITE UR
           CLOSE U
           SORT SW ASCENDING KEY SS
               USING U GIVING GE GB
           MOVE ALL N"?" TO GOT
           OPEN INPUT BE
           READ BE INTO GOT AT END CONTINUE END-READ
           CLOSE BE
           IF GOT = FILLED DISPLAY "NUMERIC-EDITED FILLED"
           ELSE DISPLAY "NUMERIC-EDITED NOT FILLED" END-IF
           MOVE ALL N"?" TO GOT
           OPEN INPUT BB
           READ BB INTO GOT AT END CONTINUE END-READ
           CLOSE BB
           IF GOT = FILLED DISPLAY "BOOLEAN FILLED"
           ELSE DISPLAY "BOOLEAN NOT FILLED" END-IF
           STOP RUN.
