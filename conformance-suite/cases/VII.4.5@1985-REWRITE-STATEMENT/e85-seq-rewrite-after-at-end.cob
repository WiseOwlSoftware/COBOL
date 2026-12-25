      *>--- conformance-case
      *> id: e85-seq-rewrite-after-at-end
      *> rules: [1985-GR-VII.4.5.4-2, 1985-GR-VII.1.3.5-L2.4]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.5.4 GR2: "The last input-output statement executed
      *> for the associated file prior to the execution of the REWRITE
      *> statement must have been a successfully executed READ
      *> statement." The second READ meets the end of the file (10), so
      *> it is not successful and the REWRITE ends with 43
      *> (§1985:VII.1.3.5). A compiler that asks only whether the last
      *> statement was a READ replaces a record and shows NOT REACHED.
      *> The USE procedure ends the run unit, so what the implementor
      *> does after a critical status decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85SRAE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85SRAE.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(4).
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
           MOVE "REC1" TO F-REC
           WRITE F-REC
           CLOSE F
           OPEN I-O F
           READ F AT END DISPLAY "NO RECORD" END-READ
           DISPLAY "READ " ST " " F-REC
           READ F AT END DISPLAY "END " ST END-READ
           MOVE "NEW1" TO F-REC
           REWRITE F-REC
           DISPLAY "NOT REACHED"
           STOP RUN.
