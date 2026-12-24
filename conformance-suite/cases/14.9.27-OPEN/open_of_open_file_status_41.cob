      *>--- conformance-case
      *> id: open_of_open_file_status_41
      *> rules: [GR-14.9.27.4-2, 2002-GR-14.8.26.3-1,
      *>    2014-GR-14.9.26.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:14.9.26.3 GR1: "The file connector referenced by
      *> file-name-1 shall not be open. If it is open, the execution of
      *> the OPEN statement is unsuccessful and the I-O status
      *> associated with file-name-1 is set to '41'." 2002 and 2023
      *> have the same words.
      *>
      *> The second OPEN is the only statement that can start the USE
      *> procedure, which shows 41. The file is still open there: the
      *> CLOSE in the procedure completes with 00. The procedure ends
      *> the run unit, so nothing depends on what an implementor does
      *> after a critical status. A compiler that reopens the file
      *> prints SECOND OPEN PASSED.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C14E01.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "c14e01.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-A.
       DATA DIVISION.
       FILE SECTION.
       FD  FA.
       01  A-REC PIC X(6).
       WORKING-STORAGE SECTION.
       01  ST-A PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       USE-A SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
       USE-A-P.
           DISPLAY "USE PROCEDURE " ST-A.
           CLOSE FA.
           DISPLAY "CLOSE " ST-A.
           STOP RUN.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           OPEN OUTPUT FA.
           DISPLAY "FIRST OPEN " ST-A.
           OPEN OUTPUT FA.
           DISPLAY "SECOND OPEN PASSED " ST-A.
           STOP RUN.
