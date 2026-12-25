      *>--- conformance-case
      *> id: e85-idx-rewrite-after-at-end
      *> rules: [1985-GR-IX.4.6.4-2]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:IX.4.6.4 GR2: "For files in the sequential access mode,
      *> the last input-output statement executed for the associated
      *> file prior to the execution of the REWRITE statement must
      *> have been a successfully executed READ statement." The second
      *> READ meets the end of the file (10), so it is not successful
      *> and the REWRITE ends with 43 (§1985:IX.1.3.4). A compiler
      *> that asks only whether the last statement was a READ replaces
      *> a record and shows NOT REACHED. The USE procedure ends the
      *> run unit, so what the implementor does after a critical
      *> status decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. X5IRAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "X5IRAE.DAT"
               ORGANIZATION IS INDEXED
               ACCESS MODE IS SEQUENTIAL
               RECORD KEY IS F-KEY
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC.
           05  F-KEY PIC X(2).
           05  F-TXT PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1-P.
           DISPLAY "USE " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F
           MOVE "K1REC1" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "READ " ST " " F-REC
           READ F AT END DISPLAY "END " ST END-READ
           MOVE "K1NEW1" TO F-REC
           REWRITE F-REC
           DISPLAY "NOT REACHED"
           STOP RUN.
