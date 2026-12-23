      *>--- conformance-case
      *> id: 2002-GR-14_8_47_3-7
      *> rules: [2002-GR-14.8.47.3-7]
      *> accept: [2002]
      *> requires: [A.3-32, A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.47.3 GR7: "If the locking mode of the write file
      *> connector is single record locking, any record lock
      *> associated with that file connector is released by the
      *> execution of the WRITE statement." LA's lock mode is
      *> automatic with no ON MULTIPLE RECORDS phrase, single record
      *> locking (§2002:12.3.4.8), so its READ locks record 1 and LB
      *> is refused it, status 51. After LA writes another record, LB
      *> reads record 1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WRLOCK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LA ASSIGN TO "wrlock.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KA
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS FS-LA.
           SELECT LB ASSIGN TO "wrlock.dat"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS KB
               LOCK MODE IS AUTOMATIC
               SHARING WITH ALL OTHER
               FILE STATUS IS FS-LB.
       DATA DIVISION.
       FILE SECTION.
       FD LA.
       01 LA-REC PIC X(4).
       FD LB.
       01 LB-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 KA PIC 9(4).
       01 KB PIC 9(4).
       01 FS-LA PIC XX.
       01 FS-LB PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT LA
           MOVE 1 TO KA
           MOVE "ONE" TO LA-REC
           WRITE LA-REC
           CLOSE LA
           OPEN I-O LA
           OPEN I-O LB
           DISPLAY "OPEN " FS-LA " " FS-LB
           MOVE 1 TO KA
           MOVE 1 TO KB
           READ LA
           DISPLAY "LA " LA-REC " " FS-LA
           READ LB
           DISPLAY "LB BEFORE THE WRITE " FS-LB
           MOVE 5 TO KA
           MOVE "FIVE" TO LA-REC
           WRITE LA-REC
           DISPLAY "WRITE " FS-LA
           MOVE SPACES TO LB-REC
           READ LB
           DISPLAY "LB AFTER THE WRITE " LB-REC " " FS-LB
           CLOSE LA LB
           STOP RUN.
