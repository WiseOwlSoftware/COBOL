      *>--- conformance-case
      *> id: e85-external-file-optional-reserve
      *> rules: [1985-GR-VII.2.3.4-1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.2.3.4 GR1: the file control entries of an external
      *> file connector in the run unit must have "The same
      *> specification for the OPTIONAL phrase" and "The same value for
      *> integer-1 in the RESERVE clause", and the same organization
      *> and access mode. Two separately compiled programs give them
      *> for EF. One file connector results: the WRITE of the called
      *> program goes to the file the caller opened. A compiler that
      *> refuses such an entry, or gives each program a file of its
      *> own, does not show the three records.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A06.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL EF ASSIGN TO "E85A06.DAT"
               RESERVE 2 AREAS
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EF IS EXTERNAL.
       01  EF-R PIC X(5).
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT EF.
           MOVE "MAIN1" TO EF-R.
           WRITE EF-R.
           CALL "E85A06S".
           MOVE "MAIN3" TO EF-R.
           WRITE EF-R.
           CLOSE EF.
           OPEN INPUT EF.
           PERFORM R1 3 TIMES.
           READ EF AT END DISPLAY "END".
           CLOSE EF.
           STOP RUN.
       R1.
           READ EF AT END DISPLAY "EARLY END".
           DISPLAY EF-R.
       END PROGRAM E85A06.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85A06S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL EF ASSIGN TO "E85A06.DAT"
               RESERVE 2 AREAS
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EF IS EXTERNAL.
       01  EF-R PIC X(5).
       PROCEDURE DIVISION.
       P1.
           MOVE "CALL2" TO EF-R.
           WRITE EF-R.
       P2.
           EXIT PROGRAM.
       END PROGRAM E85A06S.
