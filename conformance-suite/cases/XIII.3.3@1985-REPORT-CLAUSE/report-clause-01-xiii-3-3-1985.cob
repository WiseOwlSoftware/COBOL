      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XIII_3_3_4-2
      *> rules: [1985-GR-XIII.3.3.4-2]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.3.4 GR2 (THE REPORT CLAUSE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RWCTL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPT-FILE ASSIGN TO PRINTER.
       DATA DIVISION.
       FILE SECTION.
       FD  RPT-FILE
           REPORT IS RPT.
       WORKING-STORAGE SECTION.
       REPORT SECTION.
       RD  RPT
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT RPT-FILE.
           INITIATE RPT.
           GENERATE DET.
           TERMINATE RPT.
           CLOSE RPT-FILE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM RWCTL.
      *>--- test
      *> id: g85_bf22_06
      *> rules: [1985-GR-XIII.3.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:XIII.3.3.4 GR3 - an external report file connector, every
      *> FD for it a report file. RULE (cite.py OK): "If the associated
      *> file connector is an external file connector, every file
      *> description entry in the run unit which is associated with that
      *> file connector must describe it as a report file." The rule
      *> binds the programs; the obligation on the implementation is that
      *> a run unit that OBEYS it is accepted and runs. G85BF2206 and the
      *> separately compiled G85BF226S each describe the EXTERNAL file
      *> REP-F with a REPORT clause (each its own report, RM and RS, of
      *> equal 8-character lines). Only the main opens REP-F; the sub
      *> INITIATEs, GENERATEs and TERMINATEs RS on the open connector.
      *> DERIVATION: §1985:XIII.4.4.4 GR1c (cite.py OK) "PAGE-COUNTER is
      *> set to one." by each INITIATE: the main shows M-PC=01, the sub
      *> S-PC=01; checkpoints SUB-DONE after the sub returns its report,
      *> E-DONE after the main's TERMINATE and CLOSE. The report file's
      *> record structure is the implementor's (§1985:XIII.3.2.4 GR2,
      *> cite.py OK), so its content is not compared.
      *> A leg fails if the agreeing report FDs are refused or the run
      *> unit does not complete.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF2206.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REP-F ASSIGN TO "G85BF226.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  REP-F IS EXTERNAL
           REPORT IS RM.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 99.
       01  WS-PC-E PIC Z9.
       REPORT SECTION.
       RD  RM.
       01  RM-D TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC X(8) VALUE "MAINLINE".
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT REP-F.
           INITIATE RM.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           DISPLAY "M-PC=" WS-PC-E.
           GENERATE RM-D.
           CALL "G85BF226S".
           TERMINATE RM.
           CLOSE REP-F.
           DISPLAY "E-DONE".
           EXIT PROGRAM.
       END PROGRAM G85BF2206.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF226S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT REP-F ASSIGN TO "G85BF226.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  REP-F IS EXTERNAL
           REPORT IS RS.
       WORKING-STORAGE SECTION.
       01  WS-PC PIC 99.
       01  WS-PC-E PIC Z9.
       REPORT SECTION.
       RD  RS.
       01  RS-D TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC X(8) VALUE "SUB-LINE".
       PROCEDURE DIVISION.
       S1.
           INITIATE RS.
           MOVE PAGE-COUNTER TO WS-PC.
           MOVE WS-PC TO WS-PC-E
           DISPLAY "S-PC=" WS-PC-E.
           GENERATE RS-D.
           TERMINATE RS.
           DISPLAY "SUB-DONE".
           EXIT PROGRAM.
       END PROGRAM G85BF226S.
      *>--- test
      *> id: pb5638-external-report-file-both
      *> rules: [1985-GR-XIII.3.3.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5638, the control of the report-file refusal.
      *> §1985:XIII.3.3.4 GR3: every file description entry of an
      *> external file connector "must describe it as a report file".
      *> Both entries here do, each naming its own report (a report-name
      *> is local to its program, so the names may differ): the run unit
      *> translates and runs, and the main program displays DONE after
      *> the called one returns.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5638R2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "p5638r2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           REPORT IS RA.
       REPORT SECTION.
       RD  RA
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P.
           CALL "P5638R2S"
           DISPLAY "DONE"
           EXIT PROGRAM.
       END PROGRAM MP5638R2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5638R2S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "p5638r2.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           REPORT IS RB.
       REPORT SECTION.
       RD  RB
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC X(5) VALUE "WORLD".
       PROCEDURE DIVISION.
       P.
           EXIT PROGRAM.
       END PROGRAM P5638R2S.
      *>--- test
      *> id: pb5638-external-report-file-one-describer
      *> rules: [1985-GR-XIII.3.3.4-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5638 (its sweep). §1985:XIII.3.3.4 GR3: "If the
      *> associated file connector is an external file connector, every
      *> file description entry in the run unit which is associated with
      *> that file connector must describe it as a report file." The
      *> first entry writes REPORT IS RR and the second describes a
      *> record instead: refused (COBOL6847). Before the fix this
      *> compiled.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MP5638R1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "p5638r1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           REPORT IS RR.
       REPORT SECTION.
       RD  RR
           PAGE LIMIT IS 60 LINES.
       01  DET TYPE IS DETAIL LINE NUMBER IS PLUS 1.
           02  COLUMN NUMBER IS 1 PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       P.
           CALL "P5638R1S"
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM MP5638R1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P5638R1S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "p5638r1.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XF-REC PIC X(5).
       PROCEDURE DIVISION.
       P.
           EXIT PROGRAM.
       END PROGRAM P5638R1S.
      *>--- test
      *> id: 1985-SR-XIII_3_3_3-3
      *> rules: [1985-SR-XIII.3.3.3-3]
      *> portable: unverified
      *>---
      *> §1985:XIII.3.3.3 SR3 (THE REPORT CLAUSE). A refusal: the rule
      *> forbids line 19 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2371 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. RWTEST.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT RPT-FILE ASSIGN TO PRINTER.
000700 DATA DIVISION.
000800 FILE SECTION.
000900 FD  RPT-FILE
001000     REPORT IS RPT.
001100 REPORT SECTION.
001200 RD  RPT
001300     PAGE LIMIT IS 60 LINES.
001400 01  DL TYPE IS DETAIL.
001500     05  LINE NUMBER IS 1.
001600         10  COLUMN 1 PIC X(5) VALUE "HELLO".
001700 PROCEDURE DIVISION.
001800 P1.
001900     OPEN INPUT RPT-FILE.
002000     INITIATE RPT.
002100     GENERATE DL.
002200     TERMINATE RPT.
002300     CLOSE RPT-FILE.
002400     STOP RUN.
