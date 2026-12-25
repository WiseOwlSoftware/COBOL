      *>--- conformance-case
      *> id: e85-rel-rewrite-after-rewrite
      *> rules: [1985-GR-VIII.4.6.4-2, 1985-GR-VIII.1.3.4-L2.5]
      *> accept: [85]
      *> requires: [A.3-32, A.3-35]
      *> source-format: fixed
      *>---
      *> §1985:VIII.4.6.4 GR2: "For files in the sequential access mode,
      *> the last input-output statement executed for the associated file
      *> prior to the execution of the REWRITE statement must have been a
      *> successfully executed READ statement." The first REWRITE follows
      *> the READ (00). The second follows a REWRITE: 43
      *> (§1985:VIII.1.3.4). A compiler that asks only whether some READ
      *> was executed replaces the record again and shows NOT REACHED.
      *> The USE procedure ends the run unit, so what the implementor
      *> does after a critical status decides nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85RRRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85RRRW.DAT"
               ORGANIZATION IS RELATIVE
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
           MOVE "NEW1" TO F-REC
           REWRITE F-REC
           DISPLAY "REWRITE " ST
           MOVE "NEW2" TO F-REC
           REWRITE F-REC
           DISPLAY "NOT REACHED"
           STOP RUN.
