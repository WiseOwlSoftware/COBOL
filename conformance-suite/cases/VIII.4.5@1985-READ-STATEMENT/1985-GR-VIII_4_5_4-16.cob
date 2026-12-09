      *>--- conformance-case
      *> id: 1985-GR-VIII_4_5_4-16
      *> rules: [1985-GR-VIII.4.5.4-16]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The run unit's status reading
      *> (wiseowl/status-reads/85.json) is `continues`: the program
      *> goes on past a critical I-O status (39 on reldata.txt), and
      *> its expected lines hold only where the run unit does. "Certain
      *> classes of I-O status values indicate critical error
      *> conditions" and "the implementor determines what action is
      *> taken after the execution of any applicable USE AFTER STANDARD
      *> EXCEPTION procedure" (§1985:VII.1.3.5; §1985:C.2 item 43), so
      *> no portable program observes those lines. The test stays out
      *> of the portable suite and WiseOwl alone runs it.
      *> Each WRITE carries INVALID KEY: the file has no USE AFTER
      *> STANDARD EXCEPTION procedure, so §1985:VIII.4.9.3 SR3
      *> requires the phrase (kb/Work PB5076).
      *> §1985:VIII.4.5.4 GR16 (THE READ STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RLCONF.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LONG-FILE ASSIGN TO "RELDATA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT-W.
           SELECT SHORT-FILE ASSIGN TO "RELDATA"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT-R.
       DATA DIVISION.
       FILE SECTION.
       FD  LONG-FILE.
       01  LONG-REC         PIC X(20).
       FD  SHORT-FILE.
       01  SHORT-REC        PIC X(10).
       WORKING-STORAGE SECTION.
       01  WS-STAT-W        PIC XX.
       01  WS-STAT-R        PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT LONG-FILE.
           MOVE "ABCDEFGHIJKLMNOPQRST" TO LONG-REC.
           WRITE LONG-REC
               INVALID KEY DISPLAY "INVALID KEY".
           CLOSE LONG-FILE.
           DISPLAY "WRITTEN " WS-STAT-W.
           OPEN INPUT SHORT-FILE.
           DISPLAY "OPEN " WS-STAT-R.
           STOP RUN.
