      *>--- conformance-case
      *> id: e85-status-before-the-not-at-end-statement
      *> rules: [1985-GR-VII.1.3.5-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: the I-O status is set "during the execution of
      *> a CLOSE, OPEN, READ, REWRITE, or WRITE statement and prior to
      *> the execution of any imperative statement associated with that
      *> input-output statement".
      *> The statement of the NOT AT END phrase of a successful READ is
      *> such a statement. FS holds ZZ before the READ; the statement
      *> shows 00. The next READ meets the end of the file, and the
      *> statement of its AT END phrase shows 10.
      *> Fails if the status of a successful READ is stored after the
      *> NOT AT END statement (ZZ).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85NAEST.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "E85NAEST.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F.
           MOVE "REC1" TO FR.
           WRITE FR.
           CLOSE F.
           OPEN INPUT F.
           PERFORM READ-F 2 TIMES.
           CLOSE F.
           STOP RUN.
       READ-F.
           MOVE "ZZ" TO FS.
           READ F
               AT END DISPLAY "AT END " FS
               NOT AT END DISPLAY "NOT AT END " FS
           END-READ.
