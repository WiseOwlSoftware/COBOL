      *>--- conformance-case
      *> id: suite02_code_set_by_the_selected_description
      *> rules: [GR-13.18.13.4-4, 2014-GR-13.18.13.3-4,
      *>    2002-GR-13.16.13.3-4, 2014-SR-13.18.13.2-3, SR-13.18.13.3-3, 2002-SR-13.16.13.2-3]
      *> accept: {from: 2002}
      *> requires: [A.1-129, A.3-15, A.3-27, A.3-32, A.3-35, A.4.8, A.4.13]
      *> source-format: fixed
      *>---
      *> §2023:13.18.13.4 GR4 (§2014:13.18.13.3 GR4,
      *> §2002:13.16.13.3 GR4): the record description whose SELECT
      *> WHEN condition is true, or the description of the FROM
      *> operand when the file has no record description, tells
      *> which items are converted: those of usage display with the
      *> first alphabet, those of usage national with the second
      *> one. Items of another usage are not converted (NOTE).
      *> S has an entry with characters only and one with a binary
      *> item, and N has no entry. The files without the clause
      *> show the medium: the binary item keeps its value, the
      *> characters are not the ones written, and the national
      *> characters are those of UTF-16. A compiler that uses the
      *> first entry of S for each record, or converts the whole
      *> record, changes the binary value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02CSD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET OTHER-SET IS SUITE-CODE-NAME
           ALPHABET NAT-SET FOR NATIONAL IS UTF-16.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "s02csd1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT BS ASSIGN TO "s02csd1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT N ASSIGN TO "s02csd2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT BN ASSIGN TO "s02csd2.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  S CODE-SET IS OTHER-SET.
       01  S-ONE SELECT WHEN S-TEXT.
           05  S-K1 PIC X(2).
               88  S-TEXT VALUE "TX".
           05  S-C1 PIC X(2).
       01  S-TWO SELECT WHEN S-BIN.
           05  S-K2 PIC X(2).
               88  S-BIN VALUE "BI".
           05  S-B2 PIC 9(4) BINARY.
       FD  BS.
       01  BS-REC.
           05  BS-K PIC X(2).
           05  BS-B PIC 9(4) BINARY.
       FD  N RECORD CONTAINS 6 CHARACTERS
           CODE-SET IS OTHER-SET NAT-SET.
       FD  BN.
       01  BN-REC.
           05  BN-K PIC X(2).
           05  BN-B PIC 9(4) BINARY.
           05  BN-N PIC X(2).
       WORKING-STORAGE SECTION.
       01  W-REC.
           05  W-K PIC X(2) VALUE "AB".
           05  W-B PIC 9(4) BINARY VALUE 4242.
           05  W-N PIC N VALUE N"A".
       01  W-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT S N
           MOVE "TX" TO S-K1
           MOVE "AB" TO S-C1
           WRITE S-ONE
           MOVE "BI" TO S-K2
           MOVE 4242 TO S-B2
           WRITE S-TWO
           WRITE FILE N FROM W-REC
           CLOSE S N
           OPEN INPUT BS BN
           READ BS AT END DISPLAY "NO RECORD" END-READ
           IF BS-K = "TX"
               DISPLAY "S 1 NOT CONVERTED"
           ELSE
               DISPLAY "S 1 CONVERTED"
           END-IF
           READ BS AT END DISPLAY "NO RECORD" END-READ
           MOVE BS-B TO W-E
           IF BS-K = "BI"
               DISPLAY "S 2 NOT CONVERTED" W-E
           ELSE
               DISPLAY "S 2 CONVERTED" W-E
           END-IF
           READ BN AT END DISPLAY "NO RECORD" END-READ
           MOVE BN-B TO W-E
           IF BN-K = "AB"
               DISPLAY "N NOT CONVERTED" W-E
           ELSE
               DISPLAY "N CONVERTED" W-E
           END-IF
           IF BN-N = X"0041" OR BN-N = X"4100"
               DISPLAY "N NATIONAL UTF-16"
           ELSE
               DISPLAY "N NATIONAL OTHER"
           END-IF
           CLOSE BS BN
           STOP RUN.
