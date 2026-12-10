      *>--- conformance-case
      *> id: pb6752-seq-status-refused
      *> rules: [SR-14.9.51.3-21]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6752 - the control of the 85 tests of this folder
      *> named pb6752-*-write-rewrite-status: the same WRITE of a
      *> global record under an FD with no GLOBAL clause, with FILE
      *> STATUS, is refused from 2002 by §2023:14.9.51.3 SR21: "If
      *> record-name-1 is defined in a containing program and is
      *> referenced in a contained program, the file description entry
      *> for the file-name associated with record-name-1 shall contain
      *> a GLOBAL clause." WiseOwl refuses it with COBOL1757.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SF ASSIGN TO "pb6752n.dat" ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS SST.
       DATA DIVISION.
       FILE SECTION.
       FD  SF.
       01  SREC IS GLOBAL PIC X(8).
       WORKING-STORAGE SECTION.
       01  SST PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SF.
           CALL "PB6752NI".
           CLOSE SF.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6752NI.
       PROCEDURE DIVISION.
       IN-PARA.
           MOVE "INNERREC" TO SREC.
           WRITE SREC.
           EXIT PROGRAM.
       END PROGRAM PB6752NI.
       END PROGRAM PB6752N.
