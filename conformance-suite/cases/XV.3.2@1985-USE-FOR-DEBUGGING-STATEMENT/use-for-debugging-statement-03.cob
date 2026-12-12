      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XV_3_2_4-2-use-85
      *> rules: [1985-GR-XV.3.2.4-2]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR2: "After the execution of any OPEN or
      *> CLOSE statement that references file-name-1"
      *> §1985:XV.3.2.4 GR2: "After the execution of any READ
      *> statement (after any other specified USE procedure) not
      *> resulting in the execution of an associated AT END or
      *> INVALID KEY imperative statement"
      *> The debugging section of a file runs after each OPEN and
      *> CLOSE, after a READ that does not take its AT END or INVALID
      *> KEY phrase (after the USE procedure of the file), and after
      *> DELETE and START; the READ that takes AT END runs none. The
      *> READ that ends the file with no AT END phrase is 10 here, so
      *> no critical status arises.
      *> Sibling of the withdrawn 1985-GR-XV_3_2_4-2
      *> (kb/Work PB6880, PB6883, PB6888), with no critical I-O
      *> status: every I-O statement it runs is successful or an
      *> at end condition, so nothing is left to the implementor
      *> action after a critical status (§1985:VII.1.3.5).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGFILEU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TFILE ASSIGN TO "TFILE"
               FILE STATUS IS T-STAT.
           SELECT RFILE ASSIGN TO "RFILE"
               ORGANIZATION IS RELATIVE
               ACCESS MODE IS DYNAMIC
               RELATIVE KEY IS R-KEY.
       DATA DIVISION.
       FILE SECTION.
       FD  TFILE.
       01  TREC PIC X(10).
       FD  RFILE.
       01  RREC PIC X(10).
       WORKING-STORAGE SECTION.
       01  T-STAT PIC XX.
       01  R-KEY  PIC 9(4).
       01  INV    PIC X VALUE "N".
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-SEC SECTION.
           USE FOR DEBUGGING ON TFILE RFILE.
       DBG-PAR.
           DISPLAY "    DEBUG " DEBUG-NAME (1:5).
       ERR-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON TFILE.
       ERR-PAR.
           DISPLAY "    ERROR PROCEDURE " T-STAT.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           DISPLAY "OPEN OUTPUT".
           OPEN OUTPUT TFILE.
           DISPLAY "WRITE".
           MOVE "RECORD1" TO TREC.
           WRITE TREC.
           DISPLAY "CLOSE".
           CLOSE TFILE.
           DISPLAY "OPEN INPUT".
           OPEN INPUT TFILE.
           DISPLAY "READ A RECORD".
           READ TFILE AT END DISPLAY "    AT END".
           DISPLAY "READ AT END".
           READ TFILE AT END DISPLAY "    AT END".
           DISPLAY "CLOSE".
           CLOSE TFILE.
           DISPLAY "OPEN INPUT".
           OPEN INPUT TFILE.
           DISPLAY "READ A RECORD".
           READ TFILE AT END DISPLAY "    AT END".
           DISPLAY "READ AT END, NO AT END PHRASE".
           READ TFILE.
           DISPLAY "CLOSE".
           CLOSE TFILE.
       P2.
           DISPLAY "RELATIVE: OPEN OUTPUT, WRITE, CLOSE, OPEN I-O".
           OPEN OUTPUT RFILE.
           MOVE 1 TO R-KEY.
           MOVE "RELATIVE1" TO RREC.
           WRITE RREC INVALID KEY MOVE "Y" TO INV.
           CLOSE RFILE.
           OPEN I-O RFILE.
           DISPLAY "START".
           START RFILE KEY IS EQUAL TO R-KEY
               INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "START, NO SUCH RECORD".
           MOVE 5 TO R-KEY.
           START RFILE KEY IS EQUAL TO R-KEY
               INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "READ, NO SUCH RECORD".
           READ RFILE INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "REWRITE".
           MOVE 1 TO R-KEY.
           REWRITE RREC INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "DELETE".
           DELETE RFILE INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "DELETE, NO SUCH RECORD".
           DELETE RFILE INVALID KEY MOVE "Y" TO INV.
           PERFORM SHOW-INV.
           DISPLAY "CLOSE".
           CLOSE RFILE.
           EXIT PROGRAM.
       SHOW-INV.
           IF INV = "Y"
               DISPLAY "    INVALID KEY"
           ELSE
               DISPLAY "    NO INVALID KEY".
           MOVE "N" TO INV.
       END PROGRAM DBGFILEU.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-20
      *> rules: [1985-GR-XV.3.2.4-20]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR20 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 1985 audit's
      *> drafts pass (a draft that mismatched on an older build, re-run
      *> to MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGPRF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(6).
       01  WS-CONT PIC X(12).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON PARA-A.
       DBG-1.
           MOVE DEBUG-NAME TO WS-NAME.
           MOVE DEBUG-CONTENTS TO WS-CONT.
           DISPLAY WS-NAME.
           DISPLAY WS-CONT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           PERFORM PARA-A.
           DISPLAY "DONE".
           EXIT PROGRAM.
       PARA-A.
           DISPLAY "IN PARA-A".
       END PROGRAM DBGPRF.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-21
      *> rules: [1985-GR-XV.3.2.4-21]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR21 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 1985 audit's
      *> drafts pass (a draft that mismatched on an older build, re-run
      *> to MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGUSE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       OBJECT-COMPUTER. X.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT TF ASSIGN TO TESTFILE
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  TF
           LABEL RECORDS ARE STANDARD.
       01  TF-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  W-NAME PIC X(8).
       01  W-CONT PIC X(13).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-PROC SECTION.
           USE FOR DEBUGGING ON ERR-PROC.
       DBG-PARA.
           MOVE DEBUG-NAME TO W-NAME.
           MOVE DEBUG-CONTENTS TO W-CONT.
           DISPLAY W-NAME.
           DISPLAY W-CONT.
       ERR-PROC SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON TF.
       ERR-PARA.
           DISPLAY "IN ERR-PROC".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT TF.
           CLOSE TF.
           OPEN INPUT TF.
           READ TF.
           DISPLAY "DONE".
           CLOSE TF.
           EXIT PROGRAM.
       END PROGRAM DBGUSE.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-22
      *> rules: [1985-GR-XV.3.2.4-22]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR22 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGFT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WATCHED PIC X VALUE SPACE.
       01  LINE-1 PIC X(6) VALUE SPACES.
       01  LINE-2 PIC X(6) VALUE SPACES.
       01  LINE-3 PIC X(6) VALUE SPACES.
       01  CNT    PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON WATCHED PARA-B.
       DBG-1.
           ADD 1 TO CNT.
           IF CNT = 1 MOVE DEBUG-LINE TO LINE-1.
           IF CNT = 2 MOVE DEBUG-LINE TO LINE-2.
           IF CNT = 3 MOVE DEBUG-LINE TO LINE-3.
           DISPLAY "[" DEBUG-NAME "] [" DEBUG-CONTENTS (1:12) "]".
       END DECLARATIVES.
       MAIN SECTION.
       PARA-A.
           MOVE "A" TO WATCHED.
       PARA-B.
           DISPLAY "B".
           MOVE "B" TO WATCHED.
           IF LINE-1 = SPACES
               DISPLAY "DEBUG-LINE IS SPACES".
           IF LINE-1 = LINE-2
               DISPLAY "SAME STATEMENT, SAME DEBUG-LINE"
           ELSE
               DISPLAY "SAME STATEMENT, ANOTHER DEBUG-LINE".
           IF LINE-1 = LINE-3
               DISPLAY "ANOTHER STATEMENT, SAME DEBUG-LINE"
           ELSE
               DISPLAY "ANOTHER STATEMENT, ANOTHER DEBUG-LINE".
           EXIT PROGRAM.
       END PROGRAM DBGFT.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-23
      *> rules: [1985-GR-XV.3.2.4-23]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR23 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGGR23.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MCS-DEFS ASSIGN TO "mcs.json".
           SELECT DFILE1 ASSIGN TO "DFILE1".
       DATA DIVISION.
       FILE SECTION.
       FD  MCS-DEFS.
       01  DEFS-REC PIC X(60).
       FD  DFILE1.
       01  DREC PIC X(5).
       WORKING-STORAGE SECTION.
       01  BUF PIC X(10).
       01  LINE-1 PIC X(6) VALUE SPACES.
       01  LINE-2 PIC X(6) VALUE SPACES.
       01  LINE-3 PIC X(6) VALUE SPACES.
       01  CNT    PIC 9 VALUE 0.
       COMMUNICATION SECTION.
       CD  CIN FOR INPUT.
       01  CIN-REC.
           02  IN-Q    PIC X(12).
           02  IN-SUBS PIC X(36).
           02  IN-DATE PIC 9(6).
           02  IN-TIME PIC 9(8).
           02  IN-SRC  PIC X(12).
           02  IN-LEN  PIC 9(4).
           02  IN-END  PIC X.
           02  IN-STAT PIC XX.
           02  IN-CNT  PIC 9(6).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-SECT SECTION.
           USE FOR DEBUGGING ON DFILE1 CIN.
       DBG-PARA.
           IF DEBUG-NAME = "CIN"
               ADD 1 TO CNT
               DISPLAY "[" DEBUG-NAME (1:10) "]"
               DISPLAY "[" DEBUG-CONTENTS (1:87) "]"
           ELSE
               DISPLAY "[" DEBUG-NAME (1:10) "] ["
                   DEBUG-CONTENTS (1:5) "]".
           IF DEBUG-NAME = "CIN" AND CNT = 1
               MOVE DEBUG-LINE TO LINE-1.
           IF DEBUG-NAME = "CIN" AND CNT = 2
               MOVE DEBUG-LINE TO LINE-2.
           IF DEBUG-NAME = "CIN" AND CNT = 3
               MOVE DEBUG-LINE TO LINE-3.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       SEED-MCS.
           OPEN OUTPUT MCS-DEFS.
           MOVE "{""queues"":[{""name"":""Q1"",""messages"":[{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """segments"":[""HELLO""],""source"":""T1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """date"":""851231"",""time"":""23595999""},{"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """segments"":[""BYE""],""source"":""T1"","
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """date"":""860101"",""time"":""00000100""}]}],"
               TO DEFS-REC.
           WRITE DEFS-REC.
           MOVE """sources"":[{""name"":""T1""}]}"
               TO DEFS-REC.
           WRITE DEFS-REC.
           CLOSE MCS-DEFS.
       MAIN-PARA.
           OPEN OUTPUT DFILE1.
           MOVE "ABCDE" TO DREC.
           WRITE DREC.
           CLOSE DFILE1.
           OPEN INPUT DFILE1.
           READ DFILE1 AT END DISPLAY "AT END".
           CLOSE DFILE1.
           MOVE SPACES TO CIN-REC.
           MOVE "Q1" TO IN-Q.
           MOVE ZERO TO IN-CNT.
           PERFORM RCV-PARA 2 TIMES.
           ACCEPT CIN MESSAGE COUNT.
           IF LINE-1 = SPACES
               DISPLAY "DEBUG-LINE IS SPACES".
           IF LINE-1 = LINE-2
               DISPLAY "SAME STATEMENT, SAME DEBUG-LINE"
           ELSE
               DISPLAY "SAME STATEMENT, ANOTHER DEBUG-LINE".
           IF LINE-1 = LINE-3
               DISPLAY "ANOTHER STATEMENT, SAME DEBUG-LINE"
           ELSE
               DISPLAY "ANOTHER STATEMENT, ANOTHER DEBUG-LINE".
           EXIT PROGRAM.
       RCV-PARA.
           RECEIVE CIN MESSAGE INTO BUF
               NO DATA DISPLAY "NO DATA".
       END PROGRAM DBGGR23.
      *>--- test
      *> id: pb5217_debug_contents_odo_area
      *> rules: [1985-GR-XV.3.2.4-23]
      *> accept: [85]
      *>---
      *> kb/Work PB5217. X3.23-1985 USE FOR DEBUGGING general rule 23 c:
      *> "For READ, DEBUG-CONTENTS contains the entire record read." The
      *> file's record R holds an OCCURS DEPENDING ON table whose DEPENDING
      *> item N is 1 when the READ runs, so R's own current extent is 5
      *> positions; the record read is the 10-position record the WRITE
      *> released at N = 6 (fixed length 10, the largest record, at the
      *> implementor's choice of 1985 II.2.1.4.3, docs/CONFORMANCE.md
      *> DOC-A.1-147). R's DEPENDING item sizes R, never the record read.
      *>
      *> EXPECTED VALUES (derived from the rules, not from a run): the
      *> section runs after each OPEN and CLOSE and after the READ (rule
      *> 2 a, b; a WRITE is not among its triggers). The OPENs and CLOSEs
      *> are other references to the file-name (rule 23 d: spaces); the
      *> READ gives ABCDEFGHIJ. Five lines, the fourth the READ's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5217DB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb5217db.dat"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R.
           05 RK PIC X(4).
           05 RT PIC X OCCURS 1 TO 6 DEPENDING ON N.
       01  R3 PIC X(7).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  N PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON F.
       D1-P.
           DISPLAY "DBG [" DEBUG-CONTENTS (1:10) "]".
       END DECLARATIVES.
       M SECTION.
       M1.
           OPEN OUTPUT F.
           MOVE 6 TO N.
           MOVE "ABCDEFGHIJ" TO R.
           WRITE R.
           CLOSE F.
           MOVE 1 TO N.
           OPEN INPUT F.
           READ F AT END DISPLAY "EOF".
           CLOSE F.
           EXIT PROGRAM.
       END PROGRAM PB5217DB.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-24
      *> rules: [1985-GR-XV.3.2.4-24]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR24 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBG24.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DBGX PIC XX VALUE SPACES.
       01  OTHER-ITEM PIC XX VALUE "ZZ".
       01  LINE-1 PIC X(6) VALUE SPACES.
       01  LINE-2 PIC X(6) VALUE SPACES.
       01  LINE-3 PIC X(6) VALUE SPACES.
       01  CNT    PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE FOR DEBUGGING ON DBGX.
       D-PAR.
           ADD 1 TO CNT.
           IF CNT = 1 MOVE DEBUG-LINE TO LINE-1.
           IF CNT = 2 MOVE DEBUG-LINE TO LINE-2.
           IF CNT = 3 MOVE DEBUG-LINE TO LINE-3.
           DISPLAY "[" DEBUG-NAME "] [" DEBUG-CONTENTS (1:4) "]".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-PAR.
           PERFORM P-PAR 2 TIMES.
           MOVE "CD" TO DBGX.
           MOVE DBGX TO OTHER-ITEM.
           DISPLAY "DONE " OTHER-ITEM.
           IF LINE-1 = SPACES
               DISPLAY "DEBUG-LINE IS SPACES".
           IF LINE-1 = LINE-2
               DISPLAY "SAME STATEMENT, SAME DEBUG-LINE"
           ELSE
               DISPLAY "SAME STATEMENT, ANOTHER DEBUG-LINE".
           IF LINE-1 = LINE-3
               DISPLAY "ANOTHER STATEMENT, SAME DEBUG-LINE"
           ELSE
               DISPLAY "ANOTHER STATEMENT, ANOTHER DEBUG-LINE".
           EXIT PROGRAM.
       P-PAR.
           MOVE "AB" TO DBGX.
       END PROGRAM DBG24.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-3
      *> rules: [1985-GR-XV.3.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR3 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the confirmation pass
      *> (the redraft of a WEAK or WRONG record, whose filed defect was
      *> fixed; re-run to MATCH with its expectation unchanged,
      *> witnesses-85g) by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGPROC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANYCOMP.
       DATA DIVISION.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-A SECTION.
           USE FOR DEBUGGING ON PARA-A.
       DBG-A-P.
           DISPLAY "DEBUG PARA-A".
       DBG-SW SECTION.
           USE FOR DEBUGGING ON SW-PARA.
       DBG-SW-P.
           DISPLAY "DEBUG SW-PARA".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "START".
           PERFORM PARA-A.
           DISPLAY "BEFORE ALTER".
           ALTER SW-PARA TO PROCEED TO PARA-C.
           DISPLAY "AFTER ALTER".
           GO TO SW-PARA.
       PARA-A.
           DISPLAY "IN PARA-A".
       SW-PARA.
           GO TO PARA-B.
       PARA-B.
           DISPLAY "IN PARA-B".
           EXIT PROGRAM.
       PARA-C.
           DISPLAY "IN PARA-C".
           EXIT PROGRAM.
       END PROGRAM DBGPROC.
      *>--- test
      *> id: pb5275-sort-merge-in-debugging-section
      *> rules: [1985-GR-XV.3.2.4-3]
      *> portable: unverified
      *>---
      *> kb/Work PB5275 - §1985:XI.4.4.3 SR1: "A SORT statement may
      *>   appear anywhere in the Procedure Division except in the
      *>   declarative portion", and §1985:XI.4.1.3 SR1 says the same
      *>   of MERGE ("except in the declaratives portion"). A USE FOR
      *>   DEBUGGING section is a declarative section (§1985:XV.3.2.3
      *>   SR1: debugging sections follow "the DECLARATIVES header").
      *>   Expected: COBOL2700 at 85 for the MERGE and the SORT in
      *>   DBG-PARA. Fails if a debugging section is not asked.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5275DB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IN1 ASSIGN TO "P5275I1".
           SELECT IN2 ASSIGN TO "P5275I2".
           SELECT OUT1 ASSIGN TO "P5275O1".
           SELECT SW ASSIGN TO "P5275SW".
       DATA DIVISION.
       FILE SECTION.
       FD  IN1.
       01  IN1-REC PIC X(4).
       FD  IN2.
       01  IN2-REC PIC X(4).
       FD  OUT1.
       01  OUT1-REC PIC X(4).
       SD  SW.
       01  SW-REC.
           05  SK PIC X(4).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-SEC SECTION.
           USE FOR DEBUGGING ON MAIN-PARA.
       DBG-PARA.
           MERGE SW ON ASCENDING KEY SK USING IN1 IN2 GIVING OUT1.
           SORT SW ON ASCENDING KEY SK USING IN1 GIVING OUT1.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: pb5414_debug_section_subject_entry_85
      *> rules: [1985-GR-XV.3.2.4-3]
      *> accept: [85]
      *>---
      *> kb/Work PB5414. §1985:XV.3.2.4 GR3 a: the debugging section
      *> for procedure-name-1 runs "Immediately before each execution
      *> of the named procedure". Procedure-name-1 is the SECTION S2,
      *> and it is executed once each time control reaches it from
      *> outside: here a PERFORM of S2, then a GO TO S2. The GO TO P1
      *> that loops inside S2 is control moving between S2's own
      *> paragraphs, no new execution of S2, so it runs nothing.
      *> Expected output, in order: the trigger for the PERFORM, N=3
      *> (P1 ran three times, no trigger between), BACK, the trigger
      *> for the GO TO, N=3, and the run ends in S2 (STOP RUN). Why it
      *> can fail: a section subject triggered at its first paragraph's
      *> pc fires on each GO TO P1 (the pre-fix output has two more DS
      *> lines for every visit).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5414ENT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 0.
       01  K PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DS SECTION.
           USE FOR DEBUGGING ON S2.
       DS-1.
           DISPLAY "DS " DEBUG-NAME(1:2).
       END DECLARATIVES.
       S1 SECTION.
       M-1.
           PERFORM S2.
           DISPLAY "BACK".
           MOVE 0 TO N.
           GO TO S2.
       S2 SECTION.
       P1.
           ADD 1 TO N.
           IF N < 3 GO TO P1.
           MOVE N TO N-E
           DISPLAY "N=" N-E.
       P2.
           IF K = 1 EXIT PROGRAM.
           MOVE 1 TO K.
       END PROGRAM PB5414ENT.
      *>--- test
      *> id: pb5568_debug_empty_section_subject_85
      *> rules: [1985-GR-XV.3.2.4-3, 1985-GR-XV.3.2.4-16]
      *> accept: [85]
      *>---
      *> kb/Work PB5568. §1985:XV.3.2.4 GR3 a: the debugging section
      *> for procedure-name-1 runs "Immediately before each execution
      *> of the named procedure". A section may hold no paragraph
      *> (§1985:IV.6.4.1.2: "zero, one, or more successive
      *> paragraphs"), and the PERFORM of it and the fall-through into
      *> it are each an execution of that procedure. Here S0, the first
      *> procedure of the program, and the middle section S2 are both
      *> empty, and the debugging section names each. GR16: the first
      *> execution of the first nondeclarative procedure (S0) is
      *> DEBUG-CONTENTS 'START PROGRAM'; GR20: the PERFORM's control
      *> mechanism is 'PERFORM LOOP'; GR22: the implicit transfer from
      *> the previous paragraph is 'FALL THROUGH'.
      *> Expected output, in order: S0 START, M1, S2 PERF (PERFORM S2),
      *> BACK, S2 FALL (fall-through from M1 into S2), then P3 and the
      *> run ends. Why it can fail: an empty section was no pc, so the
      *> generated C# did not compile (the DEBUG-ITEM name was never
      *> declared) and, were it compiled, no trigger could fire.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5568NAM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DS SECTION.
           USE FOR DEBUGGING ON S0 S2.
       DS-1.
           DISPLAY "DS " DEBUG-NAME(1:2) " " DEBUG-CONTENTS(1:5).
       END DECLARATIVES.
       S0 SECTION.
       S1 SECTION.
       M1.
           DISPLAY "M1".
           PERFORM S2.
           DISPLAY "BACK".
       S2 SECTION.
       S3 SECTION.
       P3.
           DISPLAY "P3".
           EXIT PROGRAM.
       END PROGRAM PB5568NAM.
      *>--- test
      *> id: pb5136-debug-empty-section-subject-85
      *> rules: [1985-GR-XV.3.2.4-3, 1985-GR-XV.3.2.4-18, 1985-GR-XV.3.2.4-20, 1985-GR-XV.3.2.4-22]
      *> accept: [85]
      *>---
      *> kb/Work PB5136. A section may hold no paragraph: "A section
      *> consists of a section header followed by zero, one, or more
      *> successive paragraphs" (§1985:IV.6.4.1.2, cite.py: OK). The
      *> debugging section of EMPTYS runs "Immediately before each
      *> execution of the named procedure" (§1985:XV.3.2.4 GR3a, OK),
      *> whatever the procedure holds, so each transfer of control into
      *> the empty section fires it: the PERFORM ('PERFORM LOOP', GR20),
      *> the fall-through from MAIN ('FALL THROUGH', GR22) and the GO TO
      *> (GR18 names no DEBUG-CONTENTS, so it "remains spaces", GR11).
      *> Control then runs on through EMPTYS into NEXT1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5136E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. IBM-PC WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NM   PIC X(30).
       01  CT   PIC X(13).
       01  CNT  PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON EMPTYS.
       DBG-P.
           MOVE DEBUG-NAME TO NM.
           MOVE DEBUG-CONTENTS TO CT.
           DISPLAY "DEBUG [" NM "] [" CT "]".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           DISPLAY "PERFORM".
           PERFORM EMPTYS.
           DISPLAY "FALL".
       EMPTYS SECTION.
       NEXT1 SECTION.
       N1.
           ADD 1 TO CNT.
           IF CNT = 1
               DISPLAY "GOTO"
               GO TO EMPTYS.
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM PB5136E.
