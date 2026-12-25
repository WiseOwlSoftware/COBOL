      *>--- conformance-case
      *> id: 1985-GR-XIII_4_2_1-p1-use-85
      *> rules: [1985-GR-XIII.4.2.1-p1, 1985-GR-XIII.4.2.4-p1,
      *>    1985-GR-XIII.4.2.4-3, 1985-GR-XIII.4.5.4-4]
      *> accept: [85]
      *> requires: [A.3-28, A.3-29, A.3-30, A.3-34, A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB6888. The portable form of 1985-GR-XIII_4_2_1-p1: the one critical status of the run (38, the OPEN of a
      *> report file closed WITH LOCK, the last statement) is displayed by the USE procedure of RPT-FILE, which ends the
      *> run unit with STOP RUN (§1985:VII.1.3.5 p3 leaves what follows it to the implementor).
      *> §1985:XIII.4.2.1 p1; §1985:XIII.4.2.4 p1 (THE CLOSE STATEMENT).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-18.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 XIII.4.2.1 / XIII.4.2.4: CLOSE of a report file, with
      * REEL, UNIT (synonyms: same status), FOR REMOVAL, NO REWIND
      * and LOCK; LOCK forbids a reopen (38). REEL, UNIT and NO REWIND
      * show only their status class, 0: the status is 07 on a
      * non-reel/unit medium and 00 on a reel/unit one
      * (§1985:VII.1.3.5, "the referenced file is on a non-reel/unit
      * medium"), and which medium the ASSIGN literal names is the
      * implementor's (§1985:VII.2.3.4 GR3); WiseOwl's choice, 07 for
      * a disk file, is its own determination (D-MEDIUM-85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P04U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "P04RPT.TXT"
               FILE STATUS IS WS-ST.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       01  WS-ST PIC XX.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       DECLARATIVES.
       RPT-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RPT-FILE.
       RPT-ERR-PARA.
           DISPLAY "AFTER LOCK " WS-ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           CLOSE RPT-FILE REEL.
           DISPLAY "REEL " WS-ST(1:1).
           CLOSE RPT-FILE UNIT.
           DISPLAY "UNIT " WS-ST(1:1).
           CLOSE RPT-FILE REEL FOR REMOVAL.
           DISPLAY "REEL REMOVAL " WS-ST(1:1).
           CLOSE RPT-FILE UNIT FOR REMOVAL.
           DISPLAY "UNIT REMOVAL " WS-ST(1:1).
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE WITH NO REWIND.
           DISPLAY "NO REWIND " WS-ST(1:1).
           OPEN EXTEND RPT-FILE.
           DISPLAY "REOPEN " WS-ST.
           CLOSE RPT-FILE WITH LOCK.
           DISPLAY "LOCK " WS-ST.
           OPEN OUTPUT RPT-FILE.
           DISPLAY "NOT REACHED".
           STOP RUN.
