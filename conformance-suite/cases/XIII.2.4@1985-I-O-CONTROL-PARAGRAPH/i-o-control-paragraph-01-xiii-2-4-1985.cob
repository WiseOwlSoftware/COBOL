      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_2_4_2
      *> rules: [1985-FMT-XIII.2.4.2]
      *> accept: [85]
      *>---
      *> §1985:XIII.2.4.2 (THE I-O-CONTROL PARAGRAPH). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. IOCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WORK-FILE ASSIGN TO "WORKF".
           SELECT RPT-FILE ASSIGN TO "RPTONE".
           SELECT RPT-TWO ASSIGN TO "RPTTWO".
       I-O-CONTROL.
           SAME AREA FOR WORK-FILE RPT-FILE
           MULTIPLE FILE TAPE CONTAINS RPT-FILE POSITION 1
                                       RPT-TWO POSITION 2.
       DATA DIVISION.
       FILE SECTION.
       FD  WORK-FILE.
       01  WORK-REC PIC X(11).
       FD  RPT-FILE
           REPORT IS RPT-A.
       FD  RPT-TWO
           REPORT IS RPT-B.
       REPORT SECTION.
       RD  RPT-A.
       01  LINE-A TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "HELLO".
       RD  RPT-B.
       01  LINE-B TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "AGAIN".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT-A.
           GENERATE LINE-A.
           TERMINATE RPT-A.
           CLOSE RPT-FILE.
           OPEN OUTPUT RPT-TWO.
           INITIATE RPT-B.
           GENERATE LINE-B.
           TERMINATE RPT-B.
           CLOSE RPT-TWO.
           OPEN OUTPUT WORK-FILE.
           MOVE "SHARED AREA" TO WORK-REC.
           WRITE WORK-REC.
           CLOSE WORK-FILE.
           OPEN INPUT WORK-FILE.
           READ WORK-FILE
               AT END DISPLAY "NO RECORD"
               NOT AT END DISPLAY WORK-REC
           END-READ.
           CLOSE WORK-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM IOCTL.
      *>--- test
      *> id: 1985-GR-XIII_2_4_1-p1
      *> rules: [1985-GR-XIII.2.4.1-p1]
      *> accept: [85]
      *>---
      *> §1985:XIII.2.4.1 p1 (THE I-O-CONTROL PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-17.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * XIII.2.4.1-p1: the I-O-CONTROL paragraph of the Report Writer
      * module: a report file in a SAME AREA clause (shared memory
      * area) and in a MULTIPLE FILE TAPE clause (location on a
      * multiple file reel). PRT and SEQ are never open together.
      * Expected: REC=HELLO / RPT OK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWIOC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "rwioc1.txt".
           SELECT SEQ ASSIGN TO "rwioc2.txt".
       I-O-CONTROL.
           SAME AREA FOR PRT SEQ
           MULTIPLE FILE TAPE CONTAINS PRT POSITION 1 SEQ POSITION 2.
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-1.
       FD  SEQ.
       01  SEQ-REC PIC X(5).
       REPORT SECTION.
       RD  R-1.
       01  DE-1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X(5) VALUE "LINE1".
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT SEQ.
           MOVE "HELLO" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ.
           OPEN INPUT SEQ.
           READ SEQ AT END DISPLAY "EMPTY".
           DISPLAY "REC=" SEQ-REC.
           CLOSE SEQ.
           OPEN OUTPUT PRT.
           INITIATE R-1.
           GENERATE DE-1.
           TERMINATE R-1.
           CLOSE PRT.
           DISPLAY "RPT OK".
           EXIT PROGRAM.
       END PROGRAM RWIOC.
      *>--- test
      *> id: 1985-GR-XIII_2_4_4-1
      *> rules: [1985-GR-XIII.2.4.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.2.4.4 GR1 (THE I-O-CONTROL PARAGRAPH). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. MFTRW.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO "RPTOUT".
000700 I-O-CONTROL.
000800     MULTIPLE FILE TAPE CONTAINS RPT-FILE POSITION 1.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  RPT-FILE
001200     REPORT IS RPT-A.
001300 REPORT SECTION.
001400 RD  RPT-A
001500     PAGE LIMIT IS 60 LINES
001510     HEADING 1
001520     FIRST DETAIL 3.
001600 01  TYPE IS REPORT HEADING LINE NUMBER IS 1.
001700     05  COLUMN NUMBER IS 1 PIC X(5) VALUE "TITLE".
001710 01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
001720     05  COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
001800 PROCEDURE DIVISION.
001900 MAIN-PARA.
002000     OPEN OUTPUT RPT-FILE.
002100     INITIATE RPT-A.
002150     GENERATE DET-LINE.
002200     TERMINATE RPT-A.
002300     CLOSE RPT-FILE.
002400     DISPLAY "DONE".
002500     EXIT PROGRAM.
       END PROGRAM MFTRW.
      *>--- test
      *> id: pb5479_extend_report_file_on_multiple_file_reel_85
      *> rules: [1985-GR-XIII.2.4.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.4.5.3 SR1 admits the EXTEND phrase in the OPEN of a
      *> report file, and §1985:XIII.2.4.3 SR2 lets that file be named in
      *> a MULTIPLE FILE TAPE clause; the Sequential I-O OPEN's rule
      *> against EXTEND on a multiple file reel (§1985:VII.4.3.3 SR2) is
      *> not restated by the Report Writer OPEN (kb/Work PB5479). The
      *> program must translate and run at 85; the EXTEND positions the
      *> file after the last record (§1985:XIII.4.5.4 GR10), status 00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5479RW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5479RW"
               FILE STATUS IS FS.
       I-O-CONTROL.
           MULTIPLE FILE TAPE CONTAINS RPT-FILE POSITION 1.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT-A.
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       REPORT SECTION.
       RD  RPT-A
           PAGE LIMIT IS 60 LINES
           HEADING 1
           FIRST DETAIL 3.
       01  TYPE IS REPORT HEADING LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "TITLE".
       01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           05  COLUMN NUMBER IS 1 PIC X(4) VALUE "BODY".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           DISPLAY "OPEN OUTPUT " FS.
           INITIATE RPT-A.
           GENERATE DET-LINE.
           TERMINATE RPT-A.
           CLOSE RPT-FILE.
           OPEN EXTEND RPT-FILE.
           DISPLAY "OPEN EXTEND " FS.
           INITIATE RPT-A.
           GENERATE DET-LINE.
           TERMINATE RPT-A.
           CLOSE RPT-FILE.
           DISPLAY "CLOSE " FS.
           EXIT PROGRAM.
       END PROGRAM PB5479RW.
      *>--- test
      *> id: 1985-SR-XIII_2_4_3-2
      *> rules: [1985-SR-XIII.2.4.3-2]
      *> portable: unverified
      *>---
      *> §1985:XIII.2.4.3 SR2 (THE I-O-CONTROL PARAGRAPH). A refusal:
      *> the rule forbids line 9 of the program below, and WiseOwl
      *> refuses it at 85 with COBOL2738 there; a compiler that accepts
      *> it fails. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWSAME.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO RPTOUT.
           SELECT OTH-FILE ASSIGN TO OTHOUT.
       I-O-CONTROL.
           SAME RECORD AREA FOR RPT-FILE OTH-FILE
           MULTIPLE FILE TAPE CONTAINS RPT-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       FD  OTH-FILE.
       01  OTH-REC PIC X(80).
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  RPT-LINE TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE RPT-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "SAME AREA OK".
           STOP RUN.
      *>--- test
      *> id: pb5250_same_sort_area_report_file_85
      *> rules: [1985-SR-XIII.2.4.3-2]
      *> accept: [85]
      *>---
      *> kb/Work PB5250 - §1985:XIII.2.4.3 SR2: "A file-name that
      *> represents a report file can appear in a MULTIPLE FILE TAPE
      *> clause or in a SAME clause for which the RECORD phrase is not
      *> specified." SAME SORT AREA has no RECORD phrase, so the report
      *> file RPT-FILE may be named in it beside the sort file. The
      *> 2002 and 2023 texts bar this (§2002:12.3.6.2 SR5): the twin
      *> pb5250-same-sort-area-report-file refuses it from 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5250A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO "PB5250A.TXT".
           SELECT SRT-FILE ASSIGN TO "PB5250A.TMP".
       I-O-CONTROL.
           SAME SORT AREA FOR SRT-FILE RPT-FILE.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       SD  SRT-FILE.
       01  SRT-REC PIC X(80).
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  RPT-LINE TYPE IS DETAIL LINE NUMBER IS 1.
           05  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE RPT-LINE.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "PB5250A OK".
           EXIT PROGRAM.
       END PROGRAM PB5250A.
