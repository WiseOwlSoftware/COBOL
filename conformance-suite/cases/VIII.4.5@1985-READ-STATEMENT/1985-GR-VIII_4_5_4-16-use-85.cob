      *>--- conformance-case
      *> id: 1985-GR-VIII_4_5_4-16-use-85
      *> rules: [1985-GR-VIII.4.5.4-16]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of 1985-GR-VIII_4_5_4-16: the one critical status of the run (39, the OPEN of a file whose
      *> record description does not fit the file attributes, the last statement) is displayed by the USE procedure of SHORT-FILE,
      *> which ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor). LONG-FILE has no
      *> USE procedure, so its WRITE keeps its INVALID KEY phrase.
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
       PROGRAM-ID. RLCONFU.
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
       DECLARATIVES.
       SHORT-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON SHORT-FILE.
       SHORT-ERR-PARA.
           DISPLAY "OPEN " WS-STAT-R.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           OPEN OUTPUT LONG-FILE.
           MOVE "ABCDEFGHIJKLMNOPQRST" TO LONG-REC.
           WRITE LONG-REC
               INVALID KEY DISPLAY "INVALID KEY".
           CLOSE LONG-FILE.
           DISPLAY "WRITTEN " WS-STAT-W.
           OPEN INPUT SHORT-FILE.
           DISPLAY "NOT REACHED".
           STOP RUN.
