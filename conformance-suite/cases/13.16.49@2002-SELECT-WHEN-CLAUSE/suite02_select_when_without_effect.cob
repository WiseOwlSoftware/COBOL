      *>--- conformance-case
      *> id: suite02_select_when_without_effect
      *> rules: [2002-GR-13.16.49.3-1]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:13.16.49.3 GR1: the SELECT WHEN clauses "are
      *> evaluated for READ, REWRITE, and WRITE statements
      *> associated with that file when a CODE-SET clause or FORMAT
      *> clause is specified for the file. SELECT WHEN clauses in
      *> the file section have no effect for other statements." The
      *> file has neither clause, and the record CXYZ satisfies no
      *> condition of the two entries. It is moved, written and
      *> read back.
      *> A compiler that evaluates the clauses finds no entry and
      *> gives the I-O status of a record identification failure.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02SWN.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "s02swn.dat" FILE STATUS IS W-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-ONE SELECT WHEN IS-A.
           05  F-K1 PIC X.
               88  IS-A VALUE "A".
           05  F-T1 PIC X(3).
       01  F-TWO SELECT WHEN IS-B.
           05  F-K2 PIC X.
               88  IS-B VALUE "B".
           05  F-T2 PIC X(3).
       WORKING-STORAGE SECTION.
       01  W-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT F
           MOVE "CXYZ" TO F-ONE
           DISPLAY "MOVED " F-TWO
           WRITE F-ONE
           DISPLAY "WRITTEN " W-FS
           CLOSE F
           OPEN INPUT F
           MOVE SPACES TO F-ONE
           READ F
           DISPLAY "READ " W-FS " " F-ONE
           CLOSE F
           STOP RUN.
