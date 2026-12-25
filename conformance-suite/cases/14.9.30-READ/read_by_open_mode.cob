      *>--- conformance-case
      *> id: read_by_open_mode
      *> rules: [2002-GR-14.8.29.3-1, 2014-GR-14.9.29.3-1,
      *>    GR-14.9.30.4-2]
      *> accept: {from: 2002}
      *> requires: [A.3-32, A.4.12]
      *> source-format: fixed
      *>---
      *> §2023:14.9.30.4 GR2 (§2014:14.9.29.3 GR1, §2002:14.8.29.3
      *> GR1): "The open mode of the file connector referenced by
      *> file-name-1 shall be input or I-O. If it is any other value,
      *> the execution of the READ statement is unsuccessful and the
      *> I-O status value for file-name-1 is set to '47'."
      *> One record is read in the input mode and in the I-O mode; in
      *> the output mode the USE procedure shows 47, and its RESUME
      *> statement goes on after the READ, whose condition is fatal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RDMODES.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "rdmodes.dat" FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D-1-P.
           DISPLAY "USE " ST
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "REC1" TO F-R
           WRITE F-R
           CLOSE F
           OPEN INPUT F
           MOVE "????" TO F-R
           READ F
           DISPLAY "INPUT " ST " " F-R
           CLOSE F
           OPEN I-O F
           MOVE "????" TO F-R
           READ F
           DISPLAY "I-O " ST " " F-R
           CLOSE F
           OPEN OUTPUT F
           READ F
           DISPLAY "AFTER OUTPUT"
           CLOSE F
           STOP RUN.
