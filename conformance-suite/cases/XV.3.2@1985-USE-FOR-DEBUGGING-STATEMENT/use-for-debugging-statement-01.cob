      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-XV_3_2_2
      *> rules: [1985-FMT-XV.3.2.2, 1985-GR-XV.1.1-p3]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.2 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE FOR DEBUGGING ON P1.
       D-PARA.
           DISPLAY "DEBUG".
       END DECLARATIVES.
       MAIN SECTION.
       M-PARA.
           PERFORM P1.
           EXIT PROGRAM.
       P1.
           DISPLAY "P1".
       END PROGRAM DBGTST.
      *>--- test
      *> id: pb5292-go-to-depending-in-use-procedure-runs-debugging-section
      *> rules: [1985-GR-XV.3.2.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5292 (review R1-1). §1985:XV.3.2.4 GR1 exempts only a
      *> statement written IN a debugging section. D1 PERFORMs U-PARA THRU
      *> U-PARA3, in no debugging section: its GO TO ... DEPENDING to U-PARA2
      *> is a statement of its own, so D3 runs for U-PARA2 as it does for
      *> the plain GO TO to U-PARA3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5292G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5292GF1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       WORKING-STORAGE SECTION.
       01  K PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON MAIN-PARA.
       D1-P.
           DISPLAY "D1 " DEBUG-NAME (1:9).
           PERFORM U-PARA THRU U-PARA3.
       D3 SECTION.
           USE FOR DEBUGGING ON U-PARA2 U-PARA3.
       D3-P.
           DISPLAY "D3 " DEBUG-NAME (1:7).
       U-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       U-PARA.
           DISPLAY "U-PARA".
           GO TO U-PARA2 DEPENDING ON K.
       U-PARA2.
           DISPLAY "U-PARA2".
           GO TO U-PARA3.
       U-PARA3.
           DISPLAY "U-PARA3".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "MAIN".
           EXIT PROGRAM.
       END PROGRAM PB5292G.
      *>--- test
      *> id: pb5292-use-procedure-statement-runs-debugging-section
      *> rules: [1985-GR-XV.3.2.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5292. §1985:XV.3.2.4 GR1: "Automatic execution of a
      *> debugging section is not caused by a statement appearing in a
      *> debugging section." Only a statement written IN a debugging
      *> section is exempt: D1 PERFORMs U-PARA, a USE procedure that is
      *> in no debugging section, and U-PARA's MOVE "Z" TO W changes the
      *> item D2 monitors, so D2 runs (GR6) before U-PARA continues. The
      *> MOVE "Q" TO V in D1 itself runs no section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5292.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5292F1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       WORKING-STORAGE SECTION.
       01  W PIC X VALUE SPACE.
       01  V PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON MAIN-PARA.
       D1-P.
           DISPLAY "D1 " DEBUG-NAME (1:9).
           MOVE "Q" TO V.
           PERFORM U-PARA.
       D2 SECTION.
           USE FOR DEBUGGING ON W V.
       D2-P.
           DISPLAY "D2 " DEBUG-NAME (1:1) " " DEBUG-CONTENTS (1:1).
       U-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       U-PARA.
           MOVE "Z" TO W.
           DISPLAY "U-PARA".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "MAIN " W V.
           MOVE "Y" TO W.
           EXIT PROGRAM.
       END PROGRAM PB5292.
      *>--- test
      *> id: pb5292-write-from-debugging-section-then-use-procedure
      *> rules: [1985-GR-XV.3.2.4-1]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5292 (review R2-1). §1985:XV.3.2.4 GR1: only a statement
      *> in a debugging section is exempt. The data-name section DX runs
      *> inside WRITE R1 FROM X (before the I-O); the WRITE on a file
      *> opened INPUT then raises status 48 and the USE procedure U-SEC,
      *> which no debugging section contains, so DU (USE FOR DEBUGGING ON
      *> U-SEC) runs as well.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5292WF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "PB5292WF1"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       WORKING-STORAGE SECTION.
       01  X PIC X VALUE "Q".
       01  FS PIC XX.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DX SECTION.
           USE FOR DEBUGGING ON R1.
       DX-P.
           DISPLAY "DX " DEBUG-NAME (1:2).
       DU SECTION.
           USE FOR DEBUGGING ON U-SEC.
       DU-P.
           DISPLAY "DU " DEBUG-NAME (1:5).
       U-SEC SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       U-PARA.
           DISPLAY "U-SEC " FS.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           OPEN OUTPUT F1.
           CLOSE F1.
           OPEN INPUT F1.
           WRITE R1 FROM X.
           DISPLAY "AFTER WRITE " FS.
           CLOSE F1.
           EXIT PROGRAM.
       END PROGRAM PB5292WF.
      *>--- test
      *> id: pb5296-debug-item-receiver-twice-second-store-size-error
      *> rules: [1985-GR-XV.3.2.4-1]
      *> accept: [85]
      *>---
      *> kb/Work PB5296 (review R1-2). §1985:XV.3.2.4 GR6: the debugging
      *> section for A runs after a statement that causes A to be changed.
      *> ADD 4 TO A A stores 8 by the first receiver (A 4 -> 8, an item of
      *> PIC 9 holds 8); the second store is 12, a size error that leaves A
      *> alone (§1985:VI.6.4.2). A was changed by the statement, so D2 runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5296T.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 9 VALUE 4.
       01  A-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D2 SECTION.
           USE FOR DEBUGGING ON A.
       D2-P.
           DISPLAY "D2 " DEBUG-CONTENTS (1:1).
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           ADD 4 TO A A ON SIZE ERROR
           DISPLAY "SIZE".
           MOVE A TO A-E
           DISPLAY "A=" A-E.
           EXIT PROGRAM.
       END PROGRAM PB5296T.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-1
      *> rules: [1985-GR-XV.3.2.4-1, 1985-SR-XV.3.2.3-2]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR1 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WRONG
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> It is also the legal form of §1985:XV.3.2.3 SR2: "Except in
      *> the USE FOR DEBUGGING statement itself, there must be no
      *> reference to any non-declarative procedure within the
      *> debugging section." MAIN-PARA is named only in the USE FOR
      *> DEBUGGING statement, and the section's PERFORM names ERR-PARA,
      *> a declarative procedure (SR4 allows it with a PERFORM). WiseOwl
      *> warns (COBOL2375) on a PERFORM MAIN-PARA in its place
      *> (docs/CONFORMANCE.md D-DECLREF; kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGGR1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "F1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X.
       WORKING-STORAGE SECTION.
       01  WATCHED PIC X VALUE SPACE.
       01  CNT     PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-SECT SECTION.
           USE FOR DEBUGGING ON ERR-PARA MAIN-PARA WATCHED.
       DBG-PARA.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "DEBUG " CNT-E " [" DEBUG-NAME "]".
           IF CNT = 1
               MOVE "X" TO WATCHED
               PERFORM ERR-PARA.
       ERR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR-PARA.
           DISPLAY "ERR-PARA".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "MAIN " WATCHED.
           MOVE "Y" TO WATCHED.
           EXIT PROGRAM.
       END PROGRAM DBGGR1.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-10
      *> rules: [1985-GR-XV.3.2.4-10, 1985-GR-XV.1.1-p2]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR10 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGITM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           02  L1 OCCURS 2 TIMES.
               03  L2 OCCURS 3 TIMES.
                   04  ELEM PIC XX OCCURS 4 TIMES.
       01  WS-REC.
           02  W-LINE PIC X(6).
           02  W-S1   PIC X.
           02  W-NAME PIC X(30).
           02  W-S2   PIC X.
           02  W-SUB1 PIC X(5).
           02  W-S3   PIC X.
           02  W-SUB2 PIC X(5).
           02  W-S4   PIC X.
           02  W-SUB3 PIC X(5).
           02  W-S5   PIC X.
           02  W-REST PIC X(2).
       01  N PIC 9(4) VALUE 0.
       01  N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON ELEM.
       DBG-PARA.
           MOVE DEBUG-ITEM TO WS-REC.
           DISPLAY "[" W-S1 W-NAME W-S2 W-SUB1 W-S3 W-SUB2 W-S4
               W-SUB3 W-S5 W-REST "]".
           ADD DEBUG-SUB-1 DEBUG-SUB-2 DEBUG-SUB-3 TO N.
           MOVE N TO N-E
           DISPLAY N-E.
           IF DEBUG-LINE = W-LINE AND DEBUG-NAME = W-NAME
               DISPLAY "LINE AND NAME IN PLACE".
       END DECLARATIVES.
       MAIN SECTION.
       M0.
           MOVE "ZZ" TO ELEM (2, 3, 4).
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM DBGITM.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-11
      *> rules: [1985-GR-XV.3.2.4-11]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR11 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the triage of the
      *> drafts that did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANYCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-ITEM.
           02  WS-LINE   PIC X(6).
           02  FILLER    PIC X.
           02  WS-NAME   PIC X(30).
           02  FILLER    PIC X.
           02  WS-SUB-1  PIC X(5).
           02  FILLER    PIC X.
           02  WS-SUB-2  PIC X(5).
           02  FILLER    PIC X.
           02  WS-SUB-3  PIC X(5).
           02  FILLER    PIC X.
           02  WS-CONT   PIC X(12).
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON P1.
       D1-A.
           MOVE DEBUG-ITEM TO WS-ITEM.
           DISPLAY "[" WS-SUB-1 "][" WS-SUB-2 "][" WS-SUB-3 "]".
       END DECLARATIVES.
       MAIN SECTION.
       M0.
           GO TO P1.
       P1.
           DISPLAY "P1".
           EXIT PROGRAM.
       END PROGRAM DBGT.
      *>--- test
      *> id: pb5293-debug-contents-variable-length-group
      *> rules: [1985-GR-XV.3.2.4-11]
      *> accept: [85]
      *>---
      *> kb/Work PB5293. §1985:XV.3.2.4 GR11 moves DEBUG-CONTENTS "as if
      *> it was an alphanumeric to alphanumeric elementary move" and GR24
      *> c fills it with the content of the referenced data item; the
      *> content of a variable-length group is only the part the OCCURS
      *> DEPENDING ON item selects (§1985:VI.5.8.4 GR3), and the rest of
      *> DEBUG-CONTENTS is space-filled. G holds 5 occurrences, then 2:
      *> the second trigger shows AB and spaces, no trace of VWXYZ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5293.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 5.
       01 G.
          05 GE PIC X OCCURS 1 TO 5 DEPENDING ON N.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON G.
       D1-P.
           DISPLAY "C=[" DEBUG-CONTENTS (1:8) "]".
       END DECLARATIVES.
       MAIN SECTION.
       P1.
           MOVE "VWXYZ" TO G.
           MOVE 2 TO N.
           MOVE "AB" TO G.
           EXIT PROGRAM.
       END PROGRAM PB5293.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-12
      *> rules: [1985-GR-XV.3.2.4-12]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR12 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGLN.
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
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE FOR DEBUGGING ON WATCHED.
       D-PARA.
           ADD 1 TO CNT.
           IF CNT = 1 MOVE DEBUG-LINE TO LINE-1.
           IF CNT = 2 MOVE DEBUG-LINE TO LINE-2.
           IF CNT = 3 MOVE DEBUG-LINE TO LINE-3.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-PARA.
           PERFORM P-PARA 2 TIMES.
           MOVE "B" TO WATCHED.
           MOVE CNT TO CNT-E
           DISPLAY "EXECUTIONS " CNT-E.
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
       P-PARA.
           MOVE "A" TO WATCHED.
       END PROGRAM DBGLN.
      *>--- test
      *> id: pb5633_debug_line_empty_section_85
      *> rules: [1985-GR-XV.3.2.4-12, 1985-GR-XV.3.2.4-16]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5633. DEBUG-LINE when the subject is a section of
      *> no paragraphs (§1985:IV.6.4.1.2: "zero, one, or more
      *> successive paragraphs"). §1985:XV.3.2.4 GR16a: for the first
      *> execution of the first nondeclarative procedure "DEBUG-LINE
      *> identifies the first statement of that procedure"; S0 has
      *> none, and GR12 makes the identification the implementor's
      *> ("the implementor-defined means of identifying a particular
      *> source statement"). The choice (docs/conformance/3/
      *> D-DEBUG-PROCEDURE.md) is the section header's line: 38, the
      *> line of "S0 SECTION." in this file. GR20a: for the PERFORM
      *> of S2 "DEBUG-LINE identifies the PERFORM statement", line 42;
      *> GR22a: for the fall-through into S2 "DEBUG-LINE identifies
      *> the previous statement", DISPLAY "BACK" on line 43. The
      *> compiler's means is the statement's line in its file (the
      *> 1985-GR-XV.3.2.4-12 record), right-justified in DEBUG-LINE.
      *> Why it can fail: a change to the empty section's line (0, the
      *> next statement's line, the PERFORM's) moves the first value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5633DL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DS SECTION.
           USE FOR DEBUGGING ON S0 S2.
       DS-1.
           DISPLAY "DS " DEBUG-NAME(1:2) " " DEBUG-CONTENTS(1:5)
               " [" DEBUG-LINE "]".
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
       END PROGRAM PB5633DL.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-13
      *> rules: [1985-GR-XV.3.2.4-13]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR13 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGNAME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GROUP-QUALIFIER.
           02  ELEMENT-NAME-TWENTYX PIC X.
       01  OTHER-GROUP.
           02  ELEMENT-NAME-TWENTYX PIC X.
       01  TBL.
           02  ELEM PIC X OCCURS 5 TIMES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-A SECTION.
           USE FOR DEBUGGING ON PARA-A ELEM.
       DBG-A-P.
           DISPLAY "[" DEBUG-NAME "]".
       DBG-B SECTION.
           USE FOR DEBUGGING
               ON ELEMENT-NAME-TWENTYX OF GROUP-QUALIFIER.
       DBG-B-P.
           IF DEBUG-NAME = "ELEMENT-NAME-TWENTYX OF GROUP-"
               OR DEBUG-NAME = "ELEMENT-NAME-TWENTYX IN GROUP-"
               DISPLAY "QUALIFIED NAME, FIRST 30 CHARACTERS"
           ELSE
               DISPLAY "[" DEBUG-NAME "]".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-P.
           PERFORM PARA-A.
           MOVE "A" TO ELEM (3).
           MOVE "B" TO ELEMENT-NAME-TWENTYX OF GROUP-QUALIFIER.
           MOVE "C" TO ELEMENT-NAME-TWENTYX OF OTHER-GROUP.
           EXIT PROGRAM.
       PARA-A.
           DISPLAY "IN PARA-A".
       END PROGRAM DBGNAME.
