      *>--- conformance-case
      *> id: e85-seq-open-of-open-file
      *> rules: [1985-GR-VII.4.3.4-5, 1985-GR-VII.4.3.4-26,
      *>     1985-GR-VII.1.3.5-L2.4]
      *> accept: [85]
      *> requires: [A.3-28]
      *> source-format: fixed
      *>---
      *> §1985:VII.4.3.4 GR5: each later OPEN of a file "must be
      *> preceded by the execution of a CLOSE statement, without the
      *> REEL, UNIT, or LOCK phrase"; an OPEN of a file in the open
      *> mode has the I-O status 41 (§1985:VII.1.3.5). S1 is open INPUT
      *> and the OPEN OUTPUT is unsuccessful; "If the execution of the
      *> OPEN statement is unsuccessful, the physical file is not
      *> affected" (GR26): its record is read back. An OPEN that goes
      *> ahead empties the file. S2 is closed with the REEL phrase
      *> only, which leaves it open: 41 again. The status is shown in
      *> the USE procedures; the last one ends the run.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A13.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S1 ASSIGN TO "E85A13A.DAT"
               FILE STATUS IS ST1.
           SELECT S2 ASSIGN TO "E85A13B.DAT"
               FILE STATUS IS ST2.
       DATA DIVISION.
       FILE SECTION.
       FD  S1.
       01  R1 PIC X(4).
       FD  S2.
       01  R2 PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON S1.
       D1-P.
           DISPLAY "OPEN AFTER OPEN " ST1.
           CLOSE S1.
           MOVE SPACES TO R1.
           OPEN INPUT S1.
           READ S1 AT END DISPLAY "S1 IS EMPTY".
           DISPLAY "RECORD " R1.
           OPEN INPUT S2.
           CLOSE S2 REEL.
           OPEN INPUT S2.
           DISPLAY "S2 OPENED AGAIN".
           STOP RUN.
       D2 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON S2.
       D2-P.
           DISPLAY "OPEN AFTER CLOSE REEL " ST2.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT S1 S2.
           MOVE "ABCD" TO R1.
           WRITE R1.
           MOVE "EFGH" TO R2.
           WRITE R2.
           CLOSE S1 S2.
           OPEN INPUT S1.
           OPEN OUTPUT S1.
           DISPLAY "S1 OPENED AGAIN".
           STOP RUN.
