      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_4_2_2
      *> rules: [1985-FMT-XIII.4.2.2]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.2.2 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCLOSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-1.
       REPORT SECTION.
       RD  RPT-1
           PAGE LIMIT IS 60 LINES HEADING 1 FIRST DETAIL 3.
       01  TYPE IS REPORT HEADING LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "LINE".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT-1.
           TERMINATE RPT-1.
           CLOSE RPT-FILE WITH LOCK.
           DISPLAY "CLOSED".
           EXIT PROGRAM.
       END PROGRAM RWCLOSE.
      *>--- test
      *> id: 1985-GR-XIII_4_2_1-p1
      *> rules: [1985-GR-XIII.4.2.1-p1, 1985-GR-XIII.4.2.4-p1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XIII.4.2.1 p1; §1985:XIII.4.2.4 p1 (THE CLOSE STATEMENT).
      *> An output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-18.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 XIII.4.2.1 / XIII.4.2.4: CLOSE of a report file, with
      * REEL, UNIT (synonyms: same status), FOR REMOVAL, NO REWIND
      * and LOCK. A disk file is non-reel/unit (D-MEDIUM-85): REEL,
      * UNIT, NO REWIND give 07; LOCK forbids a reopen (38).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P04.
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
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           CLOSE RPT-FILE REEL.
           DISPLAY "REEL " WS-ST.
           CLOSE RPT-FILE UNIT.
           DISPLAY "UNIT " WS-ST.
           CLOSE RPT-FILE REEL FOR REMOVAL.
           DISPLAY "REEL REMOVAL " WS-ST.
           CLOSE RPT-FILE UNIT FOR REMOVAL.
           DISPLAY "UNIT REMOVAL " WS-ST.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE WITH NO REWIND.
           DISPLAY "NO REWIND " WS-ST.
           OPEN EXTEND RPT-FILE.
           DISPLAY "REOPEN " WS-ST.
           CLOSE RPT-FILE WITH LOCK.
           DISPLAY "LOCK " WS-ST.
           OPEN OUTPUT RPT-FILE.
           DISPLAY "AFTER LOCK " WS-ST.
           EXIT PROGRAM.
       END PROGRAM P04.
      *>--- test
      *> id: 1985-GR-XIII_4_2_1-p1-use-85
      *> rules: [1985-GR-XIII.4.2.1-p1, 1985-GR-XIII.4.2.4-p1]
      *> accept: [85]
      *> main: yes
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
      *>--- test
      *> id: pb6888-report-close-forms-85
      *> rules: [1985-GR-XIII.4.2.4-1, 1985-GR-XIII.4.2.4-4, 1985-GR-XIII.4.2.4-6]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The report-file form of the CLOSE legs of pb140_close_status and pb141_close_forms. Which storage medium
      *> the ASSIGN literal names is the implementor's (§1985:VII.2.3.4 GR3), and the status of an OPEN WITH NO REWIND, a CLOSE REEL,
      *> UNIT or NO REWIND is 07 only when "the referenced file is on a non-reel/unit medium" (§1985:VII.1.3.5), 00 otherwise: each
      *> shows only its status class, 0, successful on every category of report file (§1985:XIII.4.2.4 GR3, table 1). CLOSE REEL and CLOSE
      *> UNIT leave the file open (a GENERATE follows them); CLOSE WITH NO REWIND closes the file, which the OPEN EXTEND that follows
      *> proves (00; an OPEN of an open file ends with 41); each CLOSE updates the I-O status (GR4); a CLOSE without REEL or UNIT
      *> removes the report file from the open mode (GR6, 00). The one critical status of the run, 42 of the CLOSE of a file that is
      *> not in an open mode (GR1: "A CLOSE statement may only be executed for a file in an open mode."), the last statement, is
      *> displayed by the USE procedure, which ends the run unit with STOP RUN (§1985:VII.1.3.5 p3 leaves what follows it to the
      *> implementor). Row XIII.4.5.4-8 (the NO REWIND phrase of OPEN "will be ignored if it does not apply to the storage medium")
      *> is not this test's: whether it applies is the medium's, so no portable program observes it.
      *> kb/Work PB6897: nor is row XIII.4.2.4-2 (the three file categories) this test's: it only defines them, and the 07
      *> that told a category apart is hidden behind the status class, so no portable program shows which category a file is in.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6888RC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB6888RC.TXT"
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
           DISPLAY "CLOSED-AGAIN " WS-ST.
           STOP RUN.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           OPEN OUTPUT RPT-FILE WITH NO REWIND.
           DISPLAY "OPEN-NOREW " WS-ST(1:1).
           INITIATE RPT.
           GENERATE DTL.
           CLOSE RPT-FILE REEL.
           DISPLAY "REEL " WS-ST(1:1).
           CLOSE RPT-FILE UNIT.
           DISPLAY "UNIT " WS-ST(1:1).
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE WITH NO REWIND.
           DISPLAY "NO REWIND " WS-ST(1:1).
           OPEN EXTEND RPT-FILE.
           DISPLAY "REOPEN " WS-ST.
           CLOSE RPT-FILE.
           DISPLAY "CLOSE " WS-ST.
           CLOSE RPT-FILE.
           DISPLAY "NOT REACHED".
           STOP RUN.
