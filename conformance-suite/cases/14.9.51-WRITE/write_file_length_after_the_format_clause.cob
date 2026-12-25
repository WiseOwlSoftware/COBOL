      *>--- conformance-case
      *> id: write_file_length_after_the_format_clause
      *> rules: [GR-14.9.51.4-14, 2014-GR-14.9.47.3-15,
      *>    2002-GR-14.8.47.3-14]
      *> accept: {from: 2002}
      *> requires: [A.3-15, A.4.8, A.4.12, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:14.9.51.4 GR14 (§2014:14.9.47.3 GR15 and §2002:14.8.47.3
      *> GR14 likewise): the number of bytes of the data item
      *> referenced by identifier-1 "after any changes made to the
      *> record length by the FORMAT clause shall not be larger than
      *> the largest or smaller than the smallest number of bytes
      *> allowed by the RECORD IS VARYING clause", else the status is
      *> 44.
      *> A is a binary item of value -1234. FORMAT CHARACTER NUMERIC
      *> DATA writes it as characters, and its four digits alone are
      *> more than the 3 characters the file allows: 44, and the USE
      *> procedure runs. How many characters the implementor uses for
      *> it does not matter. The literal has 3 characters: 00.
      *> Fails when the length is measured before the item is
      *> formatted: the item is then accepted, 00. The USE procedure
      *> resumes after the WRITE, so that the run unit goes on after
      *> the fatal status.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WFFMTLN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "wffmtln.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F RECORD IS VARYING IN SIZE FROM 1 TO 3 CHARACTERS
           FORMAT CHARACTER NUMERIC DATA.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  A PIC S9(4) USAGE BINARY VALUE -1234.
       PROCEDURE DIVISION.
       DECLARATIVES.
       F-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       F-ERR-P.
           DISPLAY "USE PROCEDURE " FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT F
           WRITE FILE F FROM A
           DISPLAY "BINARY ITEM " FS
           WRITE FILE F FROM "QQQ"
           DISPLAY "LITERAL " FS
           CLOSE F
           STOP RUN.
