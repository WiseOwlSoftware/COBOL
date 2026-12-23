      *>--- conformance-case
      *> id: pb6123-keys-status-alphabetic-abnormal-2002
      *> rules: [2002-SR-12.3.4.7.2-2, 2002-SR-12.3.4.12.2-2, 2002-SR-12.3.4.5.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6123 - the abnormal half of pb5871-keys-status-alphabetic-2002: at COBOL-2002 a PIC AA item is a legal FILE
      *>   STATUS item and PIC A items are legal keys (§2002:8.5.2.1: "treated as though it were an alphanumeric data item"), so
      *>   the item holds the two characters of every status, digits too, and an unsuccessful statement is reported through it:
      *>   OPEN INPUT of a file that is not present 35 (§2002:9.1.12.5), CLOSE of a file that is not open 42, OPEN of an open file
      *>   41 and a READ after the at end condition 46 (§2002:9.1.12.6), each with the USE procedure;
      *>   a duplicate prime key and a duplicate alternate key 22 and a missing key 23 (§2002:9.1.12.4), each with the INVALID KEY
      *>   phrase, which takes precedence over the procedure (§2002:14.8.45.3 GR6); the end of the file 10 (§2002:9.1.12.3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6123K.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb6123k.dat"
              ORGANIZATION IS INDEXED
              ACCESS MODE IS DYNAMIC
              RECORD KEY IS RK
              ALTERNATE RECORD KEY IS AK
              FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 REC.
          05 RK PIC A(4).
          05 AK PIC A(3).
          05 DT PIC X(5).
       WORKING-STORAGE SECTION.
       01 FS PIC AA.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F.
       D-P.
           DISPLAY "USE " FS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN INPUT F
           DISPLAY "O1 " FS
           IF FS = "35" DISPLAY "EQUAL 35" END-IF
           CLOSE F
           DISPLAY "C1 " FS
           OPEN OUTPUT F
           DISPLAY "O2 " FS
           OPEN OUTPUT F
           DISPLAY "O3 " FS
           MOVE "ABCD" TO RK
           MOVE "XYZ" TO AK
           MOVE "HELLO" TO DT
           WRITE REC INVALID KEY DISPLAY "IK W1" END-WRITE
           DISPLAY "W1 " FS
           MOVE "XYW" TO AK
           WRITE REC INVALID KEY DISPLAY "IK W2" END-WRITE
           DISPLAY "W2 " FS
           MOVE "ABCE" TO RK
           MOVE "XYZ" TO AK
           WRITE REC INVALID KEY DISPLAY "IK W3" END-WRITE
           DISPLAY "W3 " FS
           CLOSE F
           OPEN INPUT F
           MOVE "ZZZZ" TO RK
           READ F KEY IS RK INVALID KEY DISPLAY "IK R1" END-READ
           DISPLAY "R1 " FS
           MOVE "QQQ" TO AK
           READ F KEY IS AK INVALID KEY DISPLAY "IK R2" END-READ
           DISPLAY "R2 " FS
           CLOSE F
           OPEN INPUT F
           READ F NEXT AT END DISPLAY "END R3" END-READ
           DISPLAY "R3 " FS " " RK " " AK " " DT
           READ F NEXT AT END DISPLAY "END R4" END-READ
           DISPLAY "R4 " FS
           READ F NEXT AT END DISPLAY "END R5" END-READ
           DISPLAY "R5 " FS
           CLOSE F
           DISPLAY "C2 " FS
           STOP RUN.
