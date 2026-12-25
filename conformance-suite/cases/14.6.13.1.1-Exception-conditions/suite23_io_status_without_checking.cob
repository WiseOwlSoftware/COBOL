      *>--- conformance-case
      *> id: suite23_io_status_without_checking
      *> rules: [GR-14.6.13.1.1-p4, GR-9.1.13.1-p4]
      *> accept: {from: 2023}
      *> requires: [A.3-46]
      *> source-format: fixed
      *>---
      *> §2023:14.6.13.1.1: "An I-O status is not an exception
      *> condition ... if checking for EC-I-O exception conditions is
      *> not enabled, there is no link between EC-I-O exception
      *> conditions and I-O status values." Both READ statements find
      *> the end of the file and have no AT END phrase. The first runs
      *> with checking off: the status is 10, no exception is recorded
      *> and the procedure for EC-I-O does not run. The second runs
      *> with checking on: the same status raises EC-I-O-AT-END and the
      *> procedure runs. A compiler that ties the condition to the
      *> status at once shows USE EC-I-O twice.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23IOL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "S23IOL.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D-1-P.
           DISPLAY "USE EC-I-O".
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           OPEN OUTPUT F
           CLOSE F
           OPEN INPUT F
           READ F
           DISPLAY "CHECKING OFF " FS
           IF FUNCTION EXCEPTION-STATUS = SPACES DISPLAY "NO EXCEPTION"
           ELSE DISPLAY FUNCTION EXCEPTION-STATUS END-IF
           CLOSE F.
       >>TURN EC-I-O CHECKING ON
       MAIN-2.
           OPEN INPUT F
           READ F
           DISPLAY "CHECKING ON " FS
           DISPLAY FUNCTION EXCEPTION-STATUS
           CLOSE F
           STOP RUN.
