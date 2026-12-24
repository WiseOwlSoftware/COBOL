      *>--- conformance-case
      *> id: pb141_close_forms
      *> rules: [GR-9.1.13.2-6, SR-14.9.6.3-2, GR-14.9.6.4-2,
      *>    GR-14.9.6.4-3, GR-14.9.6.4-4, FMT-14.9.6.2, DOC-A.1-24,
      *>    1985-GR-VII.4.2.4-2, 1985-GR-VIII.4.2.4-3,
      *>    1985-GR-IX.4.2.4-3, 1985-GR-XIII.4.2.4-2,
      *>    1985-GR-XIII.4.2.4-4, 1985-GR-XIII.4.2.4-6,
      *>    1985-GR-XIII.4.5.4-8, 2014-GR-14.9.6.3-3, 2014-DOC-A.1-24,
      *>    2014-GR-14.9.29.3-21, 2014-GR-14.9.47.3-21,
      *>    2014-GR-9.1.12.1-5, 2014-GR-14.9.6.3-2, 2014-GR-14.9.6.3-4,
      *>    2014-SR-14.9.6.2-2]
      *> accept: [85, 2002, 2014]
      *> requires: [2002-B.3-12, 2002-B.3-13, 2002-B.3-14, 2014-A.3-22, 2014-A.3-23, 2014-A.3-24]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The run unit's status reading
      *> (wiseowl/status-reads/85.json) is `continues`: the program
      *> goes on past a critical I-O status (42 on pb141cf.dat), and
      *> its expected lines hold only where the run unit does. "Certain
      *> classes of I-O status values indicate critical error
      *> conditions" and "the implementor determines what action is
      *> taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" (§1985:VII.1.3.5; §1985:C.2 item 43), so
      *> no portable program observes those lines. The test stays out
      *> of the portable suite and WiseOwl alone runs it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB141CF.
      *> kb/Work PB141 - ISO 14.9.6.4 Table 14, Non-unit column, derived
      *> per cell: CLOSE REEL / UNIT [FOR REMOVAL] = symbol e (successful,
      *> file REMAINS OPEN, FPI unchanged, status '07', no other action);
      *> CLOSE WITH NO REWIND = c,g (the file IS closed and the status is
      *> '07' - symbol g: executed as if no optional phrase were present,
      *> status 07). 9.1.13.2 item 6 names all three phrases. The old
      *> BindClose folded NO REWIND into a plain CLOSE ('00'), and REEL
      *> and UNIT FOR REMOVAL prove byte-identical behavior (SR2).
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT S ASSIGN TO "pb141cf.dat"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD S.
       01 S-REC PIC X(8).
       WORKING-STORAGE SECTION.
       01 WS-ST PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT S
           MOVE "DATA0001" TO S-REC
           WRITE S-REC
           CLOSE S REEL
           DISPLAY "REEL=" WS-ST
           CLOSE S UNIT FOR REMOVAL
           DISPLAY "UNITR=" WS-ST
           CLOSE S WITH NO REWIND
           DISPLAY "NOREW=" WS-ST
           CLOSE S
           DISPLAY "CLOSED=" WS-ST
           OPEN INPUT S
           DISPLAY "REOPEN=" WS-ST
           READ S AT END CONTINUE END-READ
           DISPLAY "READ=" WS-ST " REC=" S-REC
           CLOSE S
           STOP RUN.
