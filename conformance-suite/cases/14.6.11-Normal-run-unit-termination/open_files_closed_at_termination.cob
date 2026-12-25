      *>--- conformance-case
      *> id: open_files_closed_at_termination
      *> rules: [GR-14.6.11-2, 2014-GR-14.6.10-1, 2002-GR-14.5.10-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> output-file: {name: TERMKEPT.DAT, expected: open_files_closed_at_termination.dat}
      *>---
      *> §2023:14.6.11 2): "An implicit CLOSE statement without any
      *> phrases is executed for each file that is in the open mode ...
      *> Any exception processing procedures associated with these
      *> files are not executed." FIRST-FILE of the main program and
      *> KEPT-FILE of the called program are open when the called
      *> program executes STOP RUN. TERMKEPT.DAT must hold both records
      *> afterwards, and no USE procedure may display its line.
      *> Fails if a file is left without its CLOSE and the records are
      *> not written, or if a USE procedure is executed for the
      *> termination.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMMAIN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FIRST-FILE ASSIGN TO "TERMFST.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  FIRST-FILE.
       01  FIRST-REC  PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FIRST-FILE.
       D1-P.
           DISPLAY "USE PROCEDURE OF FIRST-FILE".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT FIRST-FILE
           MOVE "FIRST-01" TO FIRST-REC
           WRITE FIRST-REC
           CALL "TERMSUB"
           DISPLAY "NOT REACHED"
           STOP RUN.
       END PROGRAM TERMMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TERMSUB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT KEPT-FILE ASSIGN TO "TERMKEPT.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  KEPT-FILE.
       01  KEPT-REC  PIC X(8).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON KEPT-FILE.
       D1-P.
           DISPLAY "USE PROCEDURE OF KEPT-FILE".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN OUTPUT KEPT-FILE
           MOVE "RECORD-1" TO KEPT-REC
           WRITE KEPT-REC
           MOVE "RECORD-2" TO KEPT-REC
           WRITE KEPT-REC
           DISPLAY "STOPPING WITH FILES OPEN"
           STOP RUN.
       END PROGRAM TERMSUB.
