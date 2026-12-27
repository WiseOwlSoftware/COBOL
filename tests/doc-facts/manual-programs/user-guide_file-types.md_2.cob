       IDENTIFICATION DIVISION.
       PROGRAM-ID. SHRDEMO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT ONE-F ASSIGN TO "acct.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K1
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS S1.
           SELECT TWO-F ASSIGN TO "acct.dat"
               ORGANIZATION IS RELATIVE ACCESS MODE IS RANDOM
               RELATIVE KEY IS K2
               SHARING WITH ALL OTHER
               LOCK MODE IS MANUAL
               FILE STATUS IS S2.
       DATA DIVISION.
       FILE SECTION.
       FD ONE-F.
       01 R1 PIC X(4).
       FD TWO-F.
       01 R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01 K1 PIC 9 VALUE 1.
       01 K2 PIC 9 VALUE 1.
       01 S1 PIC XX.
       01 S2 PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT ONE-F
           MOVE "AAAA" TO R1
           WRITE R1
           CLOSE ONE-F
           OPEN I-O ONE-F
           OPEN I-O TWO-F
           READ ONE-F WITH LOCK
           READ TWO-F
           DISPLAY "locked by the other connector: " S2
           UNLOCK ONE-F
           READ TWO-F
           DISPLAY "after UNLOCK: " S2
           CLOSE ONE-F TWO-F
           STOP RUN.
