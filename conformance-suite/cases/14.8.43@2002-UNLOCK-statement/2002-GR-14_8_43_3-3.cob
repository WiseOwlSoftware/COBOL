      *>--- conformance-case
      *> id: 2002-GR-14_8_43_3-3
      *> rules: [2002-GR-14.8.43.3-3]
      *> accept: [2002]
      *> requires: [A.4.7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.8.43.3 GR3: "The execution of the UNLOCK statement
      *> causes the value of the I-O status of the file connector
      *> referenced by file-name-1 to be updated." The READ of an
      *> empty file sets the at end status 10. The UNLOCK is
      *> successful, for "The presence or absence of any record locks
      *> does not affect the success of the execution of the UNLOCK
      *> statement" (GR1), and the status becomes 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. UNLSTAT.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "unlstat.dat"
               ORGANIZATION IS SEQUENTIAL
               LOCK MODE IS MANUAL
               SHARING WITH ALL OTHER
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
           CLOSE F
           OPEN INPUT F
           READ F AT END DISPLAY "READ " FS END-READ
           UNLOCK F
           DISPLAY "UNLOCK " FS
           CLOSE F
           STOP RUN.
