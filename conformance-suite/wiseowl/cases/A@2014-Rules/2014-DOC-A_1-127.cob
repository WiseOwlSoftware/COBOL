      *>--- conformance-case
      *> id: 2014-DOC-A_1-127
      *> rules: [2014-DOC-A.1-127]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:13.18.43.3 GR2: "The implementor shall specify the
      *> calculations necessary for the user to derive the size for records
      *> on the storage medium." The determination (A.1 item 146 of
      *> 2023, shared by 2014-DOC-A.1-127):
      *>  RELATIVE    each record is one leaf entry of 6 + 8 + F bytes, F = 4
      *>    + the record's size, so an 80-byte record takes 98 bytes; a leaf
      *>    holds 4,064 / 98 = 41 of them; the file is whole pages of 4,096
      *>    bytes. 100 records written in record-number order make 11 pages,
      *>    45,056 bytes, which is 44 records of 1,024 bytes and no partial
      *>    one (status 04).
      *>  SEQUENTIAL  nothing is added to fixed-length records: 5 records of
      *>    80 bytes are 400 bytes, 100 records of 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D14A1127.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "d14a1127.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL.
           SELECT G ASSIGN TO "d14a1127.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
           SELECT H ASSIGN TO "d14a1127s.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT I ASSIGN TO "d14a1127s.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(80).
       FD G.
       01 G-REC PIC X(1024).
       FD H.
       01 H-REC PIC X(80).
       FD I.
       01 I-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 N PIC 9(5) VALUE 0.
       01 E PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           PERFORM 100 TIMES
               MOVE ALL "A" TO F-REC
               WRITE F-REC
           END-PERFORM
           CLOSE F
           OPEN INPUT G
           PERFORM UNTIL E = "Y"
               READ G
                   AT END MOVE "Y" TO E
                   NOT AT END ADD 1024 TO N
                       IF FS NOT = "00" DISPLAY "PARTIAL " FS END-IF
               END-READ
           END-PERFORM
           CLOSE G
           DISPLAY "RELATIVE   " N
           OPEN OUTPUT H
           PERFORM 5 TIMES
               MOVE "A" TO H-REC
               WRITE H-REC
           END-PERFORM
           CLOSE H
           MOVE 0 TO N
           MOVE "N" TO E
           OPEN INPUT I
           PERFORM UNTIL E = "Y"
               READ I
                   AT END MOVE "Y" TO E
                   NOT AT END ADD 4 TO N
               END-READ
           END-PERFORM
           CLOSE I
           DISPLAY "SEQUENTIAL " N
           STOP RUN.
