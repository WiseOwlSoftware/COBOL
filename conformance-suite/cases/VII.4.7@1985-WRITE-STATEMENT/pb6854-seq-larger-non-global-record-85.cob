      *>--- conformance-case
      *> id: pb6854-seq-larger-non-global-record-85
      *> rules: [1985-SR-VII.4.7.3-2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6854 (PB6752's witness gap 2) - a contained program WRITEs
      *> the global-name record SREC (8 positions) of a SEQUENTIAL file whose
      *> FD has no GLOBAL clause and has a SECOND, longer 01 that is not
      *> global: BIG, 12 positions, the record that describes the file's
      *> record area. "When the logical records of a file are described with
      *> more than one record description, these records automatically share
      *> the same record area in storage" (§1985:VII.4.4.4 GR6, cite.py
      *> --check OK).
      *> §1985:VII.4.7.3 SR2 asks only that record-name-1 be a logical record
      *> of the file; §1985:X.4.6.4 GR2 lets the contained program reference
      *> it without describing it again, and no 1985 rule asks the FD or every
      *> record of it to be GLOBAL. The WRITE puts the 8 positions of SREC on
      *> the medium and ends 00; a READ back shows them in the shared area,
      *> whose first 8 positions are BIG(1:8). (The 4 positions beyond the
      *> record read are undefined, §1985:VII.4.4.4 GR6, so the display
      *> shows only the 8.)
      *> A compiler that gives the contained program no place for BIG crashes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854Q.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6854q.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  BIG PIC X(12).
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  SST PIC XX.
       01  STAGE PIC X(8) IS GLOBAL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           MOVE "ABCDEFGH" TO STAGE.
           MOVE "ZZ" TO SST.
           CALL "PB6854QW".
           DISPLAY "W1 " SST.
           CLOSE SF.
           OPEN INPUT SF.
           READ SF AT END DISPLAY "EOF".
           DISPLAY "[" BIG(1:8) "]".
           CLOSE SF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6854QW.
       PROCEDURE DIVISION.
       WR-PARA.
           MOVE STAGE TO SREC.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6854QW.
       END PROGRAM PB6854Q.
