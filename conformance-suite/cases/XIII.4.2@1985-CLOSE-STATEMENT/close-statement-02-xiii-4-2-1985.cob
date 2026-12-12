      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIII_4_2_1-p1-use-85
      *> rules: [1985-GR-XIII.4.2.1-p1, 1985-GR-XIII.4.2.4-p1]
      *> accept: [85]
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
           EXIT PROGRAM.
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
           EXIT PROGRAM.
       END PROGRAM P04U.
      *>--- test
      *> id: pb6888-report-close-forms-85
      *> rules: [1985-GR-XIII.4.2.4-1, 1985-GR-XIII.4.2.4-4, 1985-GR-XIII.4.2.4-6]
      *> accept: [85]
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
           EXIT PROGRAM.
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
           EXIT PROGRAM.
       END PROGRAM PB6888RC.
      *>--- test
      *> id: 1985-GR-XIII_4_2_4-3
      *> rules: [1985-GR-XIII.4.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.2.4 GR3 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CLSRW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT.
       01  DTL TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE WITH NO REWIND.
           DISPLAY "CLOSED 1".
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DTL.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "CLOSED 2".
           EXIT PROGRAM.
       END PROGRAM CLSRW.
      *>--- test
      *> id: 1985-GR-XIII_4_2_4-5
      *> rules: [1985-GR-XIII.4.2.4-5]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.2.4 GR5 (THE CLOSE STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCLOSE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DETAIL-LINE TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DETAIL-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "CLOSED".
           EXIT PROGRAM.
       END PROGRAM RWCLOSE.
      *>--- test
      *> id: g85_bf18_09-use-85
      *> rules: [1985-GR-XIII.4.2.4-7]
      *> accept: [85]
      *>---
      *> kb/Work PB6888. The portable form of g85_bf18_09, first leg: "CLOSE FA PA", FA never opened, ends with the one
      *> critical status of the run, 42 of FA; its USE procedure displays that PA is still 99 (FA is closed first, §1985:XIII.4.2.4
      *> GR7) and ends the run unit with STOP RUN (§1985:VIII.1.3.4 p3 leaves what follows it to the implementor).
      *> §1985:XIII.4.2.3 SR1 - "The files referenced in the CLOSE
      *> statement need not all have the same organization or access."
      *> The first CLOSE names two report files and a relative file in
      *> the random access mode; the program must translate at 85.
      *> §1985:XIII.4.2.4 GR7 - a CLOSE naming several files is the same
      *> as a separate CLOSE for each, in the order written. A separate
      *> CLOSE of a report file updates its own I-O status
      *> (§1985:XIII.4.2.4 GR4) and removes it from the open mode
      *> (§1985:XIII.4.2.4 GR6); the relative file's CLOSE does the same
      *> (§1985:VIII.4.2.4 GR3, GR6). So each status, set to 99 before
      *> the statement, reads 00 after it (§1985:VII.1.3.5 GRL2.1 item
      *> a, §1985:VIII.1.3.4 GRL2.1 item a), and each file can be OPENed
      *> again with 00, never the "OPEN statement is attempted for a
      *> file in the open mode" status 41. Each report was ended by
      *> TERMINATE before the CLOSE (§1985:XIII.4.2.4 GR5), and each can
      *> be INITIATEd and GENERATEd again after the re-OPEN. Each leg
      *> fails if any one named file is skipped: its status stays 99, or
      *> its re-OPEN reports 41.
      *> The order clause of §1985:XIII.4.2.4 GR7: the relative file FA
      *> is never opened, so its CLOSE gets status 42, "A CLOSE
      *> statement is attempted for a file not in the open mode"
      *> (§1985:VIII.1.3.4 GRL2.5 item b). 42 is unsuccessful, so FA's
      *> USE AFTER STANDARD EXCEPTION procedure runs
      *> (§1985:VIII.4.8.4 GR5) and shows the other files' status at
      *> that moment. "CLOSE FA PA" must close FA first: PA's status is
      *> still 99 in the procedure. "CLOSE PB FA" must close PB first:
      *> its status is already 00. A 4x status is critical, and the
      *> implementor chooses the action only after the USE procedure has
      *> run (§1985:VIII.1.3.4), so the procedure's line is fixed by the
      *> 1985 text.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B1809U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PA ASSIGN TO "G85BF1809A.TXT"
               FILE STATUS IS ST1.
           SELECT PB ASSIGN TO "G85BF1809B.TXT"
               FILE STATUS IS ST2.
           SELECT RL ASSIGN TO "G85BF1809C.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS RANDOM
               RELATIVE KEY IS RK
               FILE STATUS IS ST3.
           SELECT FA ASSIGN TO "G85BF1809F.DAT"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS STA.
       DATA DIVISION.
       FILE SECTION.
       FD  PA REPORT IS REP-A.
       FD  PB REPORT IS REP-B.
       FD  RL.
       01  RL-REC PIC X(4).
       FD  FA.
       01  FA-REC PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST1 PIC XX.
       01  ST2 PIC XX.
       01  ST3 PIC XX.
       01  STA PIC XX.
       01  RK PIC 9(4).
       REPORT SECTION.
       RD  REP-A.
       01  DTL-A TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "ALPHA".
       RD  REP-B.
       01  DTL-B TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "BETA".
       PROCEDURE DIVISION.
       DECLARATIVES.
       FA-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON FA.
       FA-PARA.
           DISPLAY "USE-A " STA
               " PA=" ST1
               " PB=" ST2.
           EXIT PROGRAM.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           OPEN OUTPUT PA PB RL.
           INITIATE REP-A REP-B.
           GENERATE DTL-A.
           GENERATE DTL-B.
           TERMINATE REP-A REP-B.
           MOVE 1 TO RK.
           MOVE "CCCC" TO RL-REC.
           WRITE RL-REC INVALID KEY DISPLAY "RL INVALID".
           MOVE "99" TO ST1 ST2 ST3.
           CLOSE PB RL PA.
           DISPLAY "CLOSE-1 " ST2 " " ST3 " " ST1.
           OPEN OUTPUT PA PB.
           DISPLAY "REOPEN " ST1 " " ST2.
           OPEN INPUT RL.
           DISPLAY "REOPEN-RL " ST3.
           MOVE 1 TO RK.
           READ RL INVALID KEY DISPLAY "RL MISSING".
           DISPLAY "RL " RL-REC.
           INITIATE REP-A REP-B.
           GENERATE DTL-B.
           GENERATE DTL-A.
           TERMINATE REP-B REP-A.
           MOVE "99" TO ST1 ST2 ST3.
           CLOSE PA PB RL.
           DISPLAY "CLOSE-2 " ST1 " " ST2 " " ST3.
           OPEN OUTPUT PA.
           MOVE "99" TO STA ST1 ST2.
           CLOSE FA PA.
           DISPLAY "NOT REACHED".
           EXIT PROGRAM.
       END PROGRAM G85B1809U.
