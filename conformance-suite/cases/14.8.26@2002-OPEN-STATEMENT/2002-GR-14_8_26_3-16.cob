      *>--- conformance-case
      *> id: 2002-GR-14_8_26_3-16
      *> rules: [2002-GR-14.8.26.3-16, 2014-GR-14.9.26.3-16,
      *>    GR-14.9.27.4-18]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.26.3 GR16: "If the OUTPUT phrase is specified,
      *> the successful execution of the OPEN statement creates the
      *> physical file. After the creation of the physical file, the
      *> file contains no records." The file gets two records, and
      *> OPEN OUTPUT creates it again: the next reader is at end at
      *> once.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OPNOUT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "opnout.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 F-R PIC X(4).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           DISPLAY "CREATED " FS
           MOVE "ONE" TO F-R
           WRITE F-R
           MOVE "TWO" TO F-R
           WRITE F-R
           CLOSE F
           PERFORM LOOK
           OPEN OUTPUT F
           DISPLAY "CREATED AGAIN " FS
           CLOSE F
           PERFORM LOOK
           STOP RUN.
       LOOK.
           OPEN INPUT F
           READ F
               AT END DISPLAY "NO RECORDS"
               NOT AT END DISPLAY "RECORD " F-R
           END-READ
           CLOSE F.
