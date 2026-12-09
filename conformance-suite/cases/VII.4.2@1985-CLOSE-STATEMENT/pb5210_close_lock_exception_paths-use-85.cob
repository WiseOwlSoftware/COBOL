      *>--- conformance-case
      *> id: pb5210_close_lock_exception_paths-use-85
      *> rules: [1985-GR-VII.4.2.4-3]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.4.2.4 GR3: "The file is locked and cannot be
      *> opened again during this execution of this run unit"
      *> A file closed without LOCK is opened again (00); closed WITH
      *> LOCK it cannot be opened again in the run unit: the OPEN
      *> ends 38 in the USE procedure.
      *> Sibling of the withdrawn
      *> pb5210_close_lock_exception_paths_85 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5210XU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT N1 ASSIGN TO "pb5210ux.dat" FILE STATUS IS ST.
           SELECT N2 ASSIGN TO "pb5210ux.dat" FILE STATUS IS ST.
           SELECT S1 ASSIGN TO "pb5210ux.dat" FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD  N1.
       01  N1-REC PIC X(4).
       FD  N2.
       01  N2-REC PIC X(4).
       FD  S1.
       01  S1-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON S1.
       D1-P.
           DISPLAY "USE S1 " ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-PARA.
           OPEN OUTPUT N2.
           DISPLAY "OPEN OUTPUT N2 " ST.
           MOVE "AAAA" TO N2-REC.
           WRITE N2-REC.
           DISPLAY "WRITE N2 " ST.
           CLOSE N2.
           DISPLAY "CLOSE N2 " ST.
           OPEN INPUT N1.
           DISPLAY "OPEN INPUT N1 " ST.
           READ N1 AT END DISPLAY "N1 AT END".
           DISPLAY "READ N1 " ST " " N1-REC.
           CLOSE N1.
           DISPLAY "CLOSE N1 " ST.
           OPEN INPUT S1.
           DISPLAY "OPEN INPUT S1 " ST.
           CLOSE S1 WITH LOCK.
           DISPLAY "CLOSE S1 WITH LOCK " ST.
           OPEN INPUT S1.
           DISPLAY "UNREACHED".
           STOP RUN.
