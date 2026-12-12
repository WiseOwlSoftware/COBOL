      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VII_2_3_2
      *> rules: [1985-FMT-VII.2.3.2]
      *> accept: [85]
      *>---
      *> §1985:VII.2.3.2 (THE FILE CONTROL ENTRY). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WRONG original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEQFC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SEQ-FILE ASSIGN TO "SEQFC.DAT"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL
               FILE STATUS IS WS-STAT.
           SELECT OPTIONAL OPT-FILE
               FILE STATUS IS WS-OPT
               ACCESS SEQUENTIAL
               PADDING CHARACTER IS WS-PAD
               SEQUENTIAL
               RESERVE 2 AREAS
               ASSIGN TO "SEQFCOPT.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  SEQ-FILE
           LABEL RECORDS ARE STANDARD.
       01  SEQ-REC PIC X(5).
       FD  OPT-FILE
           LABEL RECORDS ARE STANDARD.
       01  OPT-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01  WS-STAT PIC XX.
       01  WS-OPT  PIC XX.
       01  WS-PAD  PIC X VALUE "*".
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT SEQ-FILE.
           DISPLAY WS-STAT.
           MOVE "HELLO" TO SEQ-REC.
           WRITE SEQ-REC.
           CLOSE SEQ-FILE.
           OPEN INPUT SEQ-FILE.
           READ SEQ-FILE AT END DISPLAY "EOF".
           DISPLAY SEQ-REC " " WS-STAT.
           READ SEQ-FILE AT END DISPLAY "EOF " WS-STAT.
           CLOSE SEQ-FILE.
           OPEN INPUT OPT-FILE.
           DISPLAY WS-OPT.
           READ OPT-FILE AT END DISPLAY "OPTIONAL " WS-OPT.
           CLOSE OPT-FILE.
           EXIT PROGRAM.
       END PROGRAM SEQFC.
      *>--- test
      *> id: 1985-GR-VII_2_3_1-p1
      *> rules: [1985-GR-VII.2.3.1-p1]
      *> accept: [85]
      *>---
      *> §1985:VII.2.3.1 p1 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/s-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R01BSEQALL.
      * 1985 VII.2.3: a sequential file control entry with every
      * clause of its general format, clauses after SELECT in a
      * non-canonical order (SR1 "may appear in any order").
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL SQF
               FILE STATUS IS WS-FS
               ACCESS MODE IS SEQUENTIAL
               RECORD DELIMITER IS STANDARD-1
               PADDING CHARACTER IS "*"
               ORGANIZATION IS SEQUENTIAL
               RESERVE 2 AREAS
               ASSIGN TO "r01bseqall.dat".
       DATA DIVISION.
       FILE SECTION.
       FD SQF RECORD CONTAINS 1 TO 5 CHARACTERS.
       01 SQ-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 WS-FS PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQF.
           MOVE "HELLO" TO SQ-REC.
           WRITE SQ-REC.
           CLOSE SQF.
           OPEN INPUT SQF.
           READ SQF AT END DISPLAY "EOF".
           DISPLAY "SEQ=" SQ-REC " FS=" WS-FS.
           CLOSE SQF.
           EXIT PROGRAM.
       END PROGRAM R01BSEQALL.
      *>--- test
      *> id: 1985-GR-VII_2_3_4-1
      *> rules: [1985-GR-VII.2.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:VII.2.3.4 GR1 (THE FILE CONTROL ENTRY). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTF ASSIGN TO "EXTFILE"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXTF IS EXTERNAL.
       01  EXTF-REC PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXTF.
           CALL "SUBP".
           CLOSE EXTF.
           OPEN INPUT EXTF.
           READ EXTF
               AT END DISPLAY "EOF".
           DISPLAY EXTF-REC.
           CLOSE EXTF.
           EXIT PROGRAM.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXTF ASSIGN TO "EXTFILE"
               ORGANIZATION IS SEQUENTIAL
               ACCESS MODE IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXTF IS EXTERNAL.
       01  EXTF-REC PIC X(5).
       PROCEDURE DIVISION.
       SUB-PARA.
           MOVE "HELLO" TO EXTF-REC.
           WRITE EXTF-REC.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: g85_bf19_01
      *> rules: [1985-GR-VII.2.3.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:VII.2.3.4 GR2 - OPTIONAL applies to a file opened INPUT, I-O
      *>   or EXTEND and is required for a file not necessarily present.
      *>   cite.py: OK §1985:VII.2.3.4 GR2 "The OPTIONAL phrase applies
      *>   only to files opened in the input, I-O, or extend mode".
      *> Derivation (each line of the .out):
      *>   OPEN INPUT absent optional: 05, §1985:VII.1.3.5 GRL2.1 "An OPEN
      *>   statement is successfully executed but the referenced optional
      *>   file is not present"; first READ: 10, §1985:VII.1.3.5 GRL2.2
      *>   "attempted for the first time on an optional input file that
      *>   is not present" (OPEN Table 1, §1985:VII.4.3.4 GR1).
      *>   OPEN I-O / EXTEND absent optional: 05 and the file is created
      *>   (§1985:VII.4.3.4 GR21
      *>   "with an EXTEND or I-O phrase creates the file"),
      *>   so the reopen INPUT is 00; the I-O file holds no record (10),
      *>   the EXTEND file holds EX01.
      *>   OPEN OUTPUT: OPTIONAL does not apply to output mode (GR2);
      *>   Table 1 OUTPUT/unavailable "Open causes the file to be
      *>   created": 00.
      *>   OPEN INPUT of the absent non-optional REQ-IN: 35, §1985:VII.1.3.5
      *>   GRL2.3 "is attempted on a non-optional file that is not present".
      *> Why each leg can fail: an implementation that ignores OPTIONAL
      *>   gives 35 on the first three OPENs; one that applies it to
      *>   OUTPUT gives 05 there; one that does not create the file on
      *>   I-O or EXTEND gives 35 on the reopen; one that treats a
      *>   non-OPTIONAL absent file as optional gives 05 for REQ-IN.
      *> REQ-IN's 35 is a critical status, so what follows its USE
      *>   procedure is the implementor's: nothing is DISPLAYed after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1901.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OPTIONAL OPT-IN
               ASSIGN TO "BF1901I.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-IN.
           SELECT OPTIONAL OPT-IO
               ASSIGN TO "BF1901U.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-IO.
           SELECT OPTIONAL OPT-EX
               ASSIGN TO "BF1901E.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-EX.
           SELECT OPTIONAL OPT-OU
               ASSIGN TO "BF1901O.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-OU.
           SELECT REQ-IN
               ASSIGN TO "BF1901R.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS ST-RQ.
       DATA DIVISION.
       FILE SECTION.
       FD  OPT-IN.
       01  OPT-IN-REC.
           05  OPT-IN-KEY PIC X(4).
       FD  OPT-IO.
       01  OPT-IO-REC.
           05  OPT-IO-KEY PIC X(4).
       FD  OPT-EX.
       01  OPT-EX-REC.
           05  OPT-EX-KEY PIC X(4).
       FD  OPT-OU.
       01  OPT-OU-REC.
           05  OPT-OU-KEY PIC X(4).
       FD  REQ-IN.
       01  REQ-IN-REC.
           05  REQ-IN-KEY PIC X(4).
       WORKING-STORAGE SECTION.
       01  ST-IN PIC XX VALUE "ZZ".
       01  ST-IO PIC XX VALUE "ZZ".
       01  ST-EX PIC XX VALUE "ZZ".
       01  ST-OU PIC XX VALUE "ZZ".
       01  ST-RQ PIC XX VALUE "ZZ".
       PROCEDURE DIVISION.
       DECLARATIVES.
       REQ-ERR SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON REQ-IN.
       REQ-ERR-PARA.
           DISPLAY "REQ OPEN INPUT " ST-RQ.
       END DECLARATIVES.
       MAIN-LINE SECTION.
       MAIN-PARA.
      * INPUT on an absent OPTIONAL file: 05, first READ 10.
           OPEN INPUT OPT-IN.
           DISPLAY "OPT OPEN INPUT " ST-IN.
           READ OPT-IN AT END
               DISPLAY "OPT READ AT END " ST-IN.
           CLOSE OPT-IN.
      * I-O on an absent OPTIONAL file: 05 and the file is created.
           OPEN I-O OPT-IO.
           DISPLAY "OPT OPEN I-O " ST-IO.
           CLOSE OPT-IO.
           OPEN INPUT OPT-IO.
           DISPLAY "OPT I-O REOPEN " ST-IO.
           READ OPT-IO AT END
               DISPLAY "OPT I-O FILE EMPTY " ST-IO.
           CLOSE OPT-IO.
      * EXTEND on an absent OPTIONAL file: 05, created, written.
           OPEN EXTEND OPT-EX.
           DISPLAY "OPT OPEN EXTEND " ST-EX.
           MOVE "EX01" TO OPT-EX-KEY.
           WRITE OPT-EX-REC.
           CLOSE OPT-EX.
           MOVE SPACES TO OPT-EX-KEY.
           OPEN INPUT OPT-EX.
           DISPLAY "OPT EXTEND REOPEN " ST-EX.
           READ OPT-EX AT END
               DISPLAY "OPT EXTEND NO RECORD".
           DISPLAY "OPT EXTEND RECORD " OPT-EX-KEY.
           CLOSE OPT-EX.
      * OUTPUT: the OPTIONAL phrase does not apply; normal create.
           OPEN OUTPUT OPT-OU.
           DISPLAY "OPT OPEN OUTPUT " ST-OU.
           CLOSE OPT-OU.
      * A file not declared OPTIONAL and not present: 35.
           OPEN INPUT REQ-IN.
           EXIT PROGRAM.
       END PROGRAM G85BF1901.
