      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XIII_2_3_2
      *> rules: [1985-FMT-XIII.2.3.2]
      *> accept: [85]
      *>---
      *> §1985:XIII.2.3.2 (THE FILE CONTROL ENTRY). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RWFC.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO "RPTOUT"
000700         RESERVE 1 AREA
000800         ORGANIZATION IS SEQUENTIAL
000900         ACCESS MODE IS SEQUENTIAL
001000         FILE STATUS IS WS-STAT.
001100 DATA DIVISION.
001200 FILE SECTION.
001300 FD  RPT-FILE
001400     REPORT IS RPT-1.
001500 WORKING-STORAGE SECTION.
001600 01  WS-STAT PIC XX.
001700 REPORT SECTION.
001800 RD  RPT-1.
001900 01  DET-LINE TYPE IS DETAIL LINE NUMBER IS PLUS 1.
002000     05  COLUMN 1 PIC X(5) VALUE "HELLO".
002100 PROCEDURE DIVISION.
002200 MAIN-PARA.
002300     OPEN OUTPUT RPT-FILE.
002400     DISPLAY WS-STAT.
002500     INITIATE RPT-1.
002600     GENERATE DET-LINE.
002700     TERMINATE RPT-1.
002800     CLOSE RPT-FILE.
002900     DISPLAY "DONE".
003000     EXIT PROGRAM.
       END PROGRAM RWFC.
      *>--- test
      *> id: 1985-GR-XIII_2_3_4-1
      *> rules: [1985-GR-XIII.2.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:XIII.2.3.4 GR1 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XR ASSIGN TO "XRDATA"
               RESERVE 2 AREAS
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XR IS EXTERNAL
           REPORT IS RPT-O.
       REPORT SECTION.
       RD  RPT-O.
       01  DL-O TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "OUTER".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT XR.
           CALL "INNERP".
           CLOSE XR.
           DISPLAY "OUTER CLOSED".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XR ASSIGN TO "XRDATA"
               RESERVE 2 AREAS
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  XR IS EXTERNAL
           REPORT IS RPT-I.
       WORKING-STORAGE SECTION.
       01  WS-LC PIC 99.
       01  WS-LC-E PIC Z9.
       REPORT SECTION.
       RD  RPT-I.
       01  DL-I TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
       INNER-PARA.
           INITIATE RPT-I.
           GENERATE DL-I.
           MOVE LINE-COUNTER TO WS-LC.
           MOVE WS-LC TO WS-LC-E
           DISPLAY "INNER LINE " WS-LC-E.
           TERMINATE RPT-I.
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
      *>--- test
      *> id: g85_bf19_04
      *> rules: [1985-GR-XIII.2.3.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XIII.2.3.4 GR2 - OPTIONAL applies only to a report file
      *>   opened in the extend mode; required for a report file not
      *>   necessarily present.
      *>   cite.py: OK §1985:XIII.2.3.4 GR2 "The OPTIONAL phrase applies
      *>   only to a report file opened in the extend mode".
      *> A report file is sequential (§1985:XIII.2.3.4 GR4 "A report file
      *>   has sequential organization"), so its I-O status values are the
      *>   Sequential I-O ones.
      *> Derivation (each line of the .out):
      *>   OPEN EXTEND of the absent OPTIONAL RPT-EX: OPEN Table 1
      *>   (§1985:XIII.4.5.4 GR1) EXTEND (optional file)/unavailable "Open
      *>   causes the file to be created"; status 05, §1985:VII.1.3.5
      *>   GRL2.1 "An OPEN statement is successfully executed but the
      *>   referenced optional file is not present".
      *>   §1985:XIII.4.5.4 GR14 "the successful execution of an OPEN
      *>   statement with an EXTEND phrase creates the file", so the
      *>   second OPEN EXTEND finds it available: Normal open, 00.
      *>   OPEN OUTPUT of the absent OPTIONAL RPT-OU: OPTIONAL does not
      *>   apply (GR2); Table 1 OUTPUT/unavailable creates the file: 00.
      *>   OPEN EXTEND of the absent non-optional RPT-RQ: Table 1 "Open is
      *>   unsuccessful", 35, §1985:VII.1.3.5 GRL2.3 "is attempted on a
      *>   non-optional file that is not present".
      *> Why each leg can fail: ignoring OPTIONAL gives 35 on the first
      *>   OPEN; not creating the file gives 35 on the reopen; applying
      *>   OPTIONAL to OUTPUT gives 05 there; treating RPT-RQ as optional
      *>   gives 05. RPT-RQ's 35 is critical: what follows its USE
      *>   procedure is the implementor's, so nothing is DISPLAYed after.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1904.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL RPT-EX
               ASSIGN TO "BF1904E.DAT"
               FILE STATUS IS ST-EX.
           SELECT OPTIONAL RPT-OU
               ASSIGN TO "BF1904O.DAT"
               FILE STATUS IS ST-OU.
           SELECT RPT-RQ
               ASSIGN TO "BF1904R.DAT"
               FILE STATUS IS ST-RQ.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-EX
           REPORT IS REP-EX.
       FD  RPT-OU
           REPORT IS REP-OU.
       FD  RPT-RQ
           REPORT IS REP-RQ.
       WORKING-STORAGE SECTION.
       01  ST-EX PIC XX VALUE "ZZ".
       01  ST-OU PIC XX VALUE "ZZ".
       01  ST-RQ PIC XX VALUE "ZZ".
       REPORT SECTION.
       RD  REP-EX.
       01  DL-EX TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "EX01".
       RD  REP-OU.
       01  DL-OU TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "OU01".
       RD  REP-RQ.
       01  DL-RQ TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "RQ01".
       PROCEDURE DIVISION.
       DECLARATIVES.
       REQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RPT-RQ.
       REQ-ERR-PARA.
           DISPLAY "REQ OPEN EXTEND " ST-RQ.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
      * EXTEND on an absent OPTIONAL report file: 05, created.
           OPEN EXTEND RPT-EX.
           DISPLAY "RPT OPEN EXTEND " ST-EX.
           INITIATE REP-EX.
           GENERATE DL-EX.
           TERMINATE REP-EX.
           CLOSE RPT-EX.
      * The file now exists: a second OPEN EXTEND is a normal open.
           OPEN EXTEND RPT-EX.
           DISPLAY "RPT EXTEND REOPEN " ST-EX.
           CLOSE RPT-EX.
      * OUTPUT: the OPTIONAL phrase does not apply; normal create.
           OPEN OUTPUT RPT-OU.
           DISPLAY "RPT OPEN OUTPUT " ST-OU.
           CLOSE RPT-OU.
      * A report file not declared OPTIONAL and not present: 35.
           OPEN EXTEND RPT-RQ.
           EXIT PROGRAM.
       END PROGRAM G85BF1904.
      *>--- test
      *> id: g85_bf19_04-use-85
      *> rules: [1985-GR-XIII.2.3.4-2]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB6888. The portable form of g85_bf19_04: the one critical status of the run (35 of the absent non-optional report
      *> file, the last statement) is displayed by its USE procedure, which ends the run unit with STOP RUN (§1985:VII.1.3.5 p3
      *> leaves what follows it to the implementor).
      *> §1985:XIII.2.3.4 GR2 - OPTIONAL applies only to a report file
      *>   opened in the extend mode; required for a report file not
      *>   necessarily present.
      *>   cite.py: OK §1985:XIII.2.3.4 GR2 "The OPTIONAL phrase applies
      *>   only to a report file opened in the extend mode".
      *> A report file is sequential (§1985:XIII.2.3.4 GR4 "A report file
      *>   has sequential organization"), so its I-O status values are the
      *>   Sequential I-O ones.
      *> Derivation (each line of the .out):
      *>   OPEN EXTEND of the absent OPTIONAL RPT-EX: OPEN Table 1
      *>   (§1985:XIII.4.5.4 GR1) EXTEND (optional file)/unavailable "Open
      *>   causes the file to be created"; status 05, §1985:VII.1.3.5
      *>   GRL2.1 "An OPEN statement is successfully executed but the
      *>   referenced optional file is not present".
      *>   §1985:XIII.4.5.4 GR14 "the successful execution of an OPEN
      *>   statement with an EXTEND phrase creates the file", so the
      *>   second OPEN EXTEND finds it available: Normal open, 00.
      *>   OPEN OUTPUT of the absent OPTIONAL RPT-OU: OPTIONAL does not
      *>   apply (GR2); Table 1 OUTPUT/unavailable creates the file: 00.
      *>   OPEN EXTEND of the absent non-optional RPT-RQ: Table 1 "Open is
      *>   unsuccessful", 35, §1985:VII.1.3.5 GRL2.3 "is attempted on a
      *>   non-optional file that is not present".
      *> Why each leg can fail: ignoring OPTIONAL gives 35 on the first
      *>   OPEN; not creating the file gives 35 on the reopen; applying
      *>   OPTIONAL to OUTPUT gives 05 there; treating RPT-RQ as optional
      *>   gives 05.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85B1904U.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL RPT-EX
               ASSIGN TO "BF1904E.DAT"
               FILE STATUS IS ST-EX.
           SELECT OPTIONAL RPT-OU
               ASSIGN TO "BF1904O.DAT"
               FILE STATUS IS ST-OU.
           SELECT RPT-RQ
               ASSIGN TO "BF1904R.DAT"
               FILE STATUS IS ST-RQ.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-EX
           REPORT IS REP-EX.
       FD  RPT-OU
           REPORT IS REP-OU.
       FD  RPT-RQ
           REPORT IS REP-RQ.
       WORKING-STORAGE SECTION.
       01  ST-EX PIC XX VALUE "ZZ".
       01  ST-OU PIC XX VALUE "ZZ".
       01  ST-RQ PIC XX VALUE "ZZ".
       REPORT SECTION.
       RD  REP-EX.
       01  DL-EX TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "EX01".
       RD  REP-OU.
       01  DL-OU TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "OU01".
       RD  REP-RQ.
       01  DL-RQ TYPE IS DETAIL LINE PLUS 1.
           05  COLUMN 1 PIC X(4) VALUE "RQ01".
       PROCEDURE DIVISION.
       DECLARATIVES.
       REQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON RPT-RQ.
       REQ-ERR-PARA.
           DISPLAY "REQ OPEN EXTEND " ST-RQ.
           STOP RUN.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
      * EXTEND on an absent OPTIONAL report file: 05, created.
           OPEN EXTEND RPT-EX.
           DISPLAY "RPT OPEN EXTEND " ST-EX.
           INITIATE REP-EX.
           GENERATE DL-EX.
           TERMINATE REP-EX.
           CLOSE RPT-EX.
      * The file now exists: a second OPEN EXTEND is a normal open.
           OPEN EXTEND RPT-EX.
           DISPLAY "RPT EXTEND REOPEN " ST-EX.
           CLOSE RPT-EX.
      * OUTPUT: the OPTIONAL phrase does not apply; normal create.
           OPEN OUTPUT RPT-OU.
           DISPLAY "RPT OPEN OUTPUT " ST-OU.
           CLOSE RPT-OU.
      * A report file not declared OPTIONAL and not present: 35.
           OPEN EXTEND RPT-RQ.
           STOP RUN.
