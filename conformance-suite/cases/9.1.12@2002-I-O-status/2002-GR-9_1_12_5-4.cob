      *>--- conformance-case
      *> id: 2002-GR-9_1_12_5-4
      *> rules: [2002-GR-9.1.12.5-4, 2014-GR-9.1.12.5-4]
      *> accept: [2002, 2014]
      *> requires: [A.3-32, A.3-34, A.4.12]
      *> source-format: fixed
      *>---
      *> §2002:9.1.12.5 GR4 (I-O status). An output test: the program
      *> must translate and run at 2002 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from the
      *> audit's draft, confirmed by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Portable form: after the USE procedure of a fatal condition the
      *> implementor may continue or terminate the run unit (§2002:9.1.12
      *> p3), so the procedure ends with RESUME AT NEXT STATEMENT, whose
      *> transfer of control §2002:14.8.31.3 GR2 defines.
      *> The rule names three modes, INPUT, I-O and EXTEND; each OPEN
      *> gets 35.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. IOST35.
000300 ENVIRONMENT DIVISION.
000400 INPUT-OUTPUT SECTION.
000500 FILE-CONTROL.
000600     SELECT MISSING-FILE ASSIGN TO "NOSUCHFILE35X.DAT"
000700         ORGANIZATION IS SEQUENTIAL
000800         FILE STATUS IS WS-STAT.
000900 DATA DIVISION.
001000 FILE SECTION.
001100 FD  MISSING-FILE.
001200 01  MISSING-REC PIC X(10).
001300 WORKING-STORAGE SECTION.
001400 01  WS-STAT PIC XX VALUE "00".
001500 PROCEDURE DIVISION.
001600 DECLARATIVES.
001700 ERR-SEC SECTION.
001800     USE AFTER STANDARD EXCEPTION PROCEDURE ON MISSING-FILE.
001900 ERR-PARA.
002000     DISPLAY "DECL " WS-STAT.
002050     RESUME AT NEXT STATEMENT.
002100 END DECLARATIVES.
002200 MAIN-SEC SECTION.
002300 MAIN-PARA.
002400     OPEN INPUT MISSING-FILE.
002500     DISPLAY "INPUT " WS-STAT.
002510     OPEN I-O MISSING-FILE.
002520     DISPLAY "I-O " WS-STAT.
002530     OPEN EXTEND MISSING-FILE.
002540     DISPLAY "EXTEND " WS-STAT.
002600     STOP RUN.
