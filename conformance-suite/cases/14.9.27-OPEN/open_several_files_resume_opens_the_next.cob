      *>--- conformance-case
      *> id: open_several_files_resume_opens_the_next
      *> rules: [2002-GR-14.8.26.3-19, 2014-GR-14.9.26.3-19,
      *>    GR-14.9.27.4-20]
      *> accept: {from: 2002}
      *> requires: [A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.27.4, §2014:14.9.26.3 and §2002:14.8.26.3 on more
      *> than one file-name in an OPEN statement: "the result of
      *> executing this OPEN statement is the same as if a separate
      *> OPEN statement had been written for each file-name in the
      *> same order", and a RESUME statement with the NEXT STATEMENT
      *> phrase in a declarative goes on with the next implicit OPEN
      *> statement.
      *> NOFILE is not present, so the first implicit OPEN has the
      *> I-O status 35; THERE is open after the second, and its
      *> record can be read. OPEN OUTPUT of two files creates both
      *> with the phrase of the statement. Fails if the statement is
      *> left after the first file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNSEVR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NOFILE ASSIGN TO "opnsevr-absent.dat"
               FILE STATUS IS SN.
           SELECT THERE ASSIGN TO "opnsevr1.dat" FILE STATUS IS ST.
           SELECT OTHR ASSIGN TO "opnsevr2.dat" FILE STATUS IS SO.
       DATA DIVISION.
       FILE SECTION.
       FD NOFILE.
       01 NOFILE-R PIC X(4).
       FD THERE.
       01 THERE-R PIC X(4).
       FD OTHR.
       01 OTHR-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 SN PIC XX VALUE "??".
       01 ST PIC XX VALUE "??".
       01 SO PIC XX VALUE "??".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON NOFILE.
       D-1-P.
           DISPLAY "USE " SN " " ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT THERE OTHR
           DISPLAY "OUTPUT " ST " " SO
           MOVE "ONE" TO THERE-R
           WRITE THERE-R
           MOVE "TWO" TO OTHR-R
           WRITE OTHR-R
           CLOSE THERE OTHR
           MOVE "??" TO ST SO
           OPEN INPUT NOFILE THERE OTHR
           DISPLAY "INPUT " SN " " ST " " SO
           READ THERE
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY "RECORD " THERE-R
           END-READ
           READ OTHR
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY "RECORD " OTHR-R
           END-READ
           CLOSE THERE OTHR
           STOP RUN.
