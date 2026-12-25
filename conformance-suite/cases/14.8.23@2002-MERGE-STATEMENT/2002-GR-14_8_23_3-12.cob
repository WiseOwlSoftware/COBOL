      *>--- conformance-case
      *> id: 2002-GR-14_8_23_3-12
      *> rules: [2002-GR-14.8.23.3-12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.23.3 GR12 a): each GIVING file is opened as by
      *> OPEN OUTPUT, and "If a fatal exception condition exists as a
      *> result of this implicit OPEN statement and there is an
      *> applicable USE procedure that completes normally, processing
      *> for the file connector that caused the exception condition
      *> is bypassed." O1 has been closed WITH LOCK, so its OPEN is
      *> unsuccessful with 38; its USE procedure completes, and the
      *> MERGE still writes O2.
      *> b): "If an exception condition exists as a result of this
      *> implicit WRITE statement and there is an applicable USE
      *> procedure that completes normally, the MERGE continues
      *> execution". O3 is an indexed file whose prime key is the key
      *> of the MERGE. Two of the merged records have the key AA, so
      *> the second is unsuccessful with an invalid key condition,
      *> status 21 or 22; its USE procedure completes, and the record
      *> after it is written.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGGIVE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT I1 ASSIGN TO "mrggiv1.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I2 ASSIGN TO "mrggiv2.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT O1 ASSIGN TO "mrggivo1.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS O1-ST.
           SELECT O2 ASSIGN TO "mrggivo2.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS O2-ST.
           SELECT O3 ASSIGN TO "mrggivo3.dat"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS O3-K
               FILE STATUS IS O3-ST.
           SELECT SW ASSIGN TO "mrggiv.srt".
           SELECT SV ASSIGN TO "mrggvv.srt".
       DATA DIVISION.
       FILE SECTION.
       FD I1
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON W-LEN.
       01 I1-R PIC X(6).
       FD I2
           RECORD IS VARYING IN SIZE FROM 2 TO 6 CHARACTERS
           DEPENDING ON W-LEN.
       01 I2-R PIC X(6).
       FD O1.
       01 O1-R PIC X(6).
       FD O2.
       01 O2-R PIC X(6).
       FD O3.
       01 O3-R.
          05 O3-K PIC X(2).
          05 O3-D PIC X(4).
       SD SW.
       01 SW-R PIC X(6).
       SD SV.
       01 SV-R.
          05 SV-K PIC X(2).
          05 SV-D PIC X(4).
       WORKING-STORAGE SECTION.
       01 W-LEN PIC 9.
       01 EOF-SW PIC X.
       01 O1-ST PIC XX.
       01 O2-ST PIC XX.
       01 O3-ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       E-1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON O1.
       E-1-P.
           DISPLAY "  USE PROCEDURE OF O1 " O1-ST.
       E-3 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON O3.
       E-3-P.
           DISPLAY "  USE PROCEDURE OF O3 " O3-ST (1:1).
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT I1
           MOVE "AA" TO I1-R
           MOVE 2 TO W-LEN
           WRITE I1-R
           MOVE "CCcc" TO I1-R
           MOVE 4 TO W-LEN
           WRITE I1-R
           CLOSE I1
           OPEN OUTPUT I2
           MOVE "BBbbbb" TO I2-R
           MOVE 6 TO W-LEN
           WRITE I2-R
           CLOSE I2
           OPEN OUTPUT O1
           CLOSE O1 WITH LOCK
           DISPLAY "OPEN"
           MERGE SW ON ASCENDING KEY SW-R USING I1 I2 GIVING O1 O2
           OPEN INPUT O2
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               READ O2
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "  O2 [" O2-R "]"
               END-READ
           END-PERFORM
           CLOSE O2
           OPEN OUTPUT I2
           MOVE "AAsame" TO I2-R
           MOVE 6 TO W-LEN
           WRITE I2-R
           CLOSE I2
           DISPLAY "WRITE"
           MERGE SV ON ASCENDING KEY SV-K USING I1 I2 GIVING O3
           OPEN INPUT O3
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               READ O3
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END DISPLAY "  O3 [" O3-R "]"
               END-READ
           END-PERFORM
           CLOSE O3
           STOP RUN.
