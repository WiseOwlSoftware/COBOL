      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XV_3_2_4-14
      *> rules: [1985-GR-XV.3.2.4-14]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR14 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGSUB.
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
       01  TBL1.
           02  ONE PIC X OCCURS 5 TIMES INDEXED BY IX.
       01  SUB PIC 9 VALUE 2.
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
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE FOR DEBUGGING ON ELEM ONE.
       D-PAR.
           MOVE DEBUG-ITEM TO WS-REC.
           DISPLAY W-NAME (1:4) " [" W-SUB1 "] [" W-SUB2 "] ["
               W-SUB3 "]".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-PAR.
           MOVE "AA" TO ELEM (2, 3, 4).
           MOVE "BB" TO ELEM (1, SUB, 3).
           SET IX TO 5.
           MOVE "C" TO ONE (IX).
           MOVE "D" TO ONE (IX - 3).
           EXIT PROGRAM.
       END PROGRAM DBGSUB.
      *>--- test
      *> id: pb5385-debug-receiver-at-store-removed-2002
      *> rules: [1985-GR-XV.3.2.4-14]
      *> portable: unverified
      *>---
      *> kb/Work PB5385, the refusal beside
      *> pb5385-debug-receiver-identified-at-store. The debugging
      *> section whose DEBUG-SUB-1 the receiver's store identifies
      *> (§1985:XV.3.2.4 GR14, §1985:VI.6.19.4 GR2) is a 1985 rule: the
      *> USE FOR DEBUGGING declarative is not in the 2002 standard, so
      *> from 2002 on the same program is refused with COBOL0902.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5385R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 NT PIC 9 OCCURS 5 TIMES.
       01  SUB PIC 9.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON NT.
       D1P.
           DISPLAY "D1 [" DEBUG-SUB-1 "]".
       END DECLARATIVES.
       M SECTION.
       M1.
           MOVE 1 TO SUB.
           MOVE 3 TO SUB NT (SUB).
           STOP RUN.
      *>--- test
      *> id: pb5294-debug-sub-evaluated-once
      *> rules: [1985-GR-XV.3.2.4-14, 1985-GR-XV.3.2.4-24]
      *> accept: [85]
      *>---
      *> kb/Work PB5294. §1985:XV.3.2.4 GR14: "the occurrence number of
      *> each level" of the reference enters DEBUG-SUB-n, and GR24 makes
      *> DEBUG-CONTENTS the content of "the data item referenced by
      *> identifier-1". A subscript is "evaluated only once as the first
      *> operation of the execution of that statement" (§1985:IV.4.3.8),
      *> so MOVE TE (SUB) TO SUB, which changes its own subscript, is a
      *> reference to TE (2), the occurrence SUB named when the statement
      *> began: DEBUG-SUB-1 is +0002 and DEBUG-CONTENTS is 4, TE (2)'s
      *> content, whatever SUB holds afterwards.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5294.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           02  TE PIC 9 OCCURS 5 TIMES.
       01  SUB PIC 9 VALUE 2.
       01  DEBUG-SUB-1-E PIC +9999.
       01  SUB-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D2 SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF TE.
       D2P.
           MOVE DEBUG-SUB-1 TO DEBUG-SUB-1-E
           DISPLAY "D2 [" DEBUG-SUB-1-E "] [" DEBUG-CONTENTS (1:1) "]".
       END DECLARATIVES.
       M SECTION.
       M1.
           MOVE 4 TO TE (2).
           MOVE TE (SUB) TO SUB.
           MOVE SUB TO SUB-E
           DISPLAY "SUB=" SUB-E.
           EXIT PROGRAM.
       END PROGRAM PB5294.
      *>--- test
      *> id: pb5385-debug-receiver-identified-at-store
      *> rules: [1985-GR-XV.3.2.4-14, 1985-GR-XV.3.2.4-24]
      *> accept: [85]
      *>---
      *> kb/Work PB5385. §1985:XV.3.2.4 GR14: for the reference that
      *> causes the section, "the occurrence number of each level is
      *> entered in" DEBUG-SUB-n, and GR24c makes DEBUG-CONTENTS the
      *> item's content "at the time that control passes to the
      *> debugging section". A subscript is evaluated at the start of
      *> its statement "Unless otherwise specified by the rules for a
      *> statement" (§1985:IV.4.3.8), and these statements specify
      *> otherwise for their receivers, so the reference is the
      *> occurrence the receiver's store identified:
      *> A MOVE: "Any length evaluation or subscripting associated with
      *>   identifier-2 is evaluated immediately before the data is
      *>   moved to the respective data item" (§1985:VI.6.19.4 GR2), so
      *>   MOVE 3 TO SUB NT (SUB) stores NT (3): [+0003] [3]. Fails if
      *>   the section describes NT (1), where SUB pointed at the start.
      *> B the same rule the other way round: MOVE 4 TO NT (SUB) SUB
      *>   stores NT (1) before SUB changes: [+0001] [4]. Fails if the
      *>   section reads the subscript after the statement.
      *> C, D ADD and COMPUTE with several results are "written in the
      *>   same left-to-right sequence that the multiple results are
      *>   specified" (§1985:VI.6.4.6 GR2): ADD 1 TO SUB NT (SUB)
      *>   stores NT (2), COMPUTE SUB NT (SUB) = 4 stores NT (4).
      *> E DIVIDE: "the subscript is evaluated immediately before the
      *>   remainder is stored" (§1985:VI.6.11.4 GR4): SUB is 3 first.
      *> F SET: "Any subscripting associated with identifier-1 is
      *>   evaluated immediately before the value of the respective
      *>   data item is changed" (§1985:VI.6.23.4 GR3d): NT (5).
      *> G a size error on the quotient leaves "the contents of the
      *>   data items referenced by both identifier-3 and identifier-4"
      *>   unchanged (§1985:VI.6.11.4 GR8a), so NT is not changed and
      *>   its section for the item alone does not run (GR6c). Fails if
      *>   a D1 line follows "G SIZE ERROR".
      *> H READ INTO: "Any subscripting associated with identifier-1 is
      *>   evaluated after the record has been read and immediately
      *>   before it is moved to the data item" (§1985:VII.4.4.4 GR8b):
      *>   the record read carries FR-SUB = 3, so XE (3) receives "3Z".
      *>   The second READ reaches the end of the file: "The implied
      *>   MOVE statement does not occur if the execution of the READ
      *>   statement was unsuccessful" (the same rule), and "If
      *>   identifier-1 is specified in a phrase that is not executed
      *>   or evaluated, the associated debugging section is not
      *>   executed" (§1985:XV.3.2.4 GR6): "H AT END" and no D1 line,
      *>   X unchanged.
      *> I an ALL REFERENCES section runs for a statement that names
      *>   the item (GR5) although the zero divisor stored nothing: SUB
      *>   still holds 2, so the reference is A-E (2).
      *> J INITIALIZE: "all operations are performed as if a series of
      *>   MOVE statements had been written, each of which has an
      *>   elementary item as its receiving field" (§1985:VI.6.17.4
      *>   GR2), each identifier-1 "in the order (left to right) of the
      *>   appearance of identifier-1" (GR6): INITIALIZE SUB NT (SUB)
      *>   sets SUB to 3 first and so stores NT (3): [+0003] [3].
      *>   Fails if the section describes NT (1).
      *> K the other order, with a second category: SUB is still 1
      *>   when XE (SUB) is initialized, then SUB becomes 2:
      *>   [+0001] [QQ].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5385.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB5385F".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           05 FR-SUB PIC 9.
           05 FR-X   PIC X.
       WORKING-STORAGE SECTION.
       01  T.
           05 NT PIC 9 OCCURS 5 TIMES.
       01  X.
           05 XE PIC X(2) OCCURS 5 TIMES INDEXED BY IX.
       01  A-TAB.
           05 A-E PIC 9 OCCURS 5 TIMES.
       01  SUB PIC 9.
       01  Q   PIC 9.
       01  DEBUG-SUB-1-E PIC +9999.
       01  SUB-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON NT XE.
       D1P.
           MOVE DEBUG-SUB-1 TO DEBUG-SUB-1-E
           DISPLAY "D1 " DEBUG-NAME (1:2) " [" DEBUG-SUB-1-E "] ["
               DEBUG-CONTENTS (1:2) "]".
       D2 SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF A-E.
       D2P.
           MOVE DEBUG-SUB-1 TO DEBUG-SUB-1-E
           DISPLAY "D2 " DEBUG-NAME (1:3) " [" DEBUG-SUB-1-E "] ["
               DEBUG-CONTENTS (1:1) "]".
       END DECLARATIVES.
       M SECTION.
       M1.
           MOVE ZERO TO T. MOVE 1 TO SUB.
           MOVE 3 TO SUB NT (SUB).
           DISPLAY "A " T.
           MOVE ZERO TO T. MOVE 1 TO SUB.
           MOVE 4 TO NT (SUB) SUB.
           DISPLAY "B " T.
           MOVE ZERO TO T. MOVE 1 TO SUB.
           ADD 1 TO SUB NT (SUB).
           DISPLAY "C " T.
           MOVE ZERO TO T. MOVE 1 TO SUB.
           COMPUTE SUB NT (SUB) = 4.
           DISPLAY "D " T.
           MOVE ZERO TO T. MOVE 1 TO SUB.
           DIVIDE 7 BY 2 GIVING SUB REMAINDER NT (SUB).
           DISPLAY "E " T.
           MOVE ZERO TO T. MOVE 1 TO SUB. SET IX TO 5.
           SET SUB NT (SUB) TO IX.
           DISPLAY "F " T.
           MOVE ZERO TO T. MOVE 1 TO SUB.
           DIVIDE 50 BY 2 GIVING Q REMAINDER NT (SUB)
               ON SIZE ERROR
               DISPLAY "G SIZE ERROR".
           DISPLAY "G " T.
           OPEN OUTPUT F. MOVE "3Z" TO FR. WRITE FR. CLOSE F.
           MOVE ALL "." TO X.
           OPEN INPUT F. MOVE "1A" TO FR.
           READ F INTO XE (FR-SUB) AT END
           DISPLAY "H AT END".
           DISPLAY "H " X.
           READ F INTO XE (FR-SUB) AT END
           DISPLAY "H AT END".
           CLOSE F.
           DISPLAY "H " X.
           MOVE ZERO TO A-TAB. MOVE 2 TO SUB.
           DIVIDE 7 BY 0 GIVING SUB REMAINDER A-E (SUB)
               ON SIZE ERROR
               DISPLAY "I SIZE ERROR".
           MOVE SUB TO SUB-E
           DISPLAY "I " A-TAB " " SUB-E.
           MOVE ZERO TO T. MOVE 1 TO SUB.
           INITIALIZE SUB NT (SUB) REPLACING NUMERIC DATA BY 3.
           MOVE SUB TO SUB-E
           DISPLAY "J " T " " SUB-E.
           MOVE ALL "." TO X. MOVE 1 TO SUB.
           INITIALIZE XE (SUB) SUB REPLACING NUMERIC DATA BY 2
               ALPHANUMERIC DATA BY "QQ".
           MOVE SUB TO SUB-E
           DISPLAY "K " X " " SUB-E.
           EXIT PROGRAM.
       END PROGRAM PB5385.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-15
      *> rules: [1985-GR-XV.3.2.4-15]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR15 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGCONT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WIDE-FILE ASSIGN TO "WIDE".
       DATA DIVISION.
       FILE SECTION.
       FD  WIDE-FILE.
       01  WIDE-REC.
           02  FILLER    PIC X(149).
           02  WIDE-LAST PIC X.
       WORKING-STORAGE SECTION.
       01  SRC.
           02  FILLER PIC X(199) VALUE ALL "A".
           02  FILLER PIC X VALUE "Z".
       01  BIG PIC X(200) VALUE SPACES.
       01  SMALL PIC X VALUE SPACE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON BIG SMALL WIDE-FILE.
       D1-A.
           IF DEBUG-NAME = "BIG"
               IF DEBUG-CONTENTS (1:200) = SRC
                   DISPLAY "BIG   200 [" DEBUG-CONTENTS (198:3) "]"
               ELSE
                   DISPLAY "BIG   NOT ITS CONTENT".
           IF DEBUG-NAME = "SMALL"
               DISPLAY "SMALL   1 [" DEBUG-CONTENTS (1:3) "]".
           IF DEBUG-NAME = "WIDE-FILE"
               DISPLAY "RECORD 150 [" DEBUG-CONTENTS (148:3) "]".
       END DECLARATIVES.
       M SECTION.
       M1.
           MOVE SRC TO BIG.
           MOVE "S" TO SMALL.
           OPEN OUTPUT WIDE-FILE.
           MOVE ALL "R" TO WIDE-REC.
           MOVE "W" TO WIDE-LAST.
           WRITE WIDE-REC.
           CLOSE WIDE-FILE.
           OPEN INPUT WIDE-FILE.
           READ WIDE-FILE AT END DISPLAY "AT END".
           CLOSE WIDE-FILE.
           EXIT PROGRAM.
       END PROGRAM DBGCONT.
      *>--- test
      *> id: pb4978_debug_all_subscript_85
      *> rules: [1985-GR-XV.3.2.4-15]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB4978. At COBOL-85 an elementary item under a table is
      *> referenced as a whole table by a function argument subscripted
      *> ALL (§1985:IV.4.3.8.2.3 SR7: "The subscript ALL may be used only
      *> when the subscripted identifier is used as a function argument";
      *> §1989:p.A-28: "the effect is as if each table element associated
      *> with that subscript position were specified"), so SEARCH
      *> identifier-1 is not the only whole-table reference there.
      *> §1985:XV.3.2.4 GR24c: "DEBUG-CONTENTS contains the content of the
      *> data item referenced by identifier-1", every occurrence of F in
      *> storage order, and GR15 makes DEBUG-CONTENTS "large enough to
      *> contain the data required": 50 positions here (10 occurrences of
      *> PIC X(5)). The second reference, F (2), is one occurrence.
      *> Expected: the first run shows occurrences 1, 2 and 10 of the
      *> whole table (AAAAA, BBBBB at 6, JJJJJ at 46); the second shows
      *> BBBBB and spaces after it.
      *> Why it can fail: a DEBUG-CONTENTS sized to one occurrence of F
      *> (the narrowing kb/Work PB4978 proposed) truncates the first run
      *> at position 5, and position 46 shows spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4978AL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 E OCCURS 10.
             10 F PIC X(5).
       01 X PIC X(5).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DS SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF F.
       DS-1.
           DISPLAY "DS [" DEBUG-CONTENTS (1:10) "] ["
               DEBUG-CONTENTS (46:5) "]".
       END DECLARATIVES.
       M SECTION.
       M1.
           MOVE "AAAAABBBBBCCCCCDDDDDEEEEEFFFFFGGGGGHHHHHIIIIIJJJJJ"
               TO TB.
           MOVE FUNCTION MAX (F (ALL)) TO X.
           DISPLAY X.
           MOVE F (2) TO X.
           DISPLAY X.
           EXIT PROGRAM.
       END PROGRAM PB4978AL.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-16
      *> rules: [1985-GR-XV.3.2.4-16]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR16 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 1985 audit's
      *> drafts pass (a draft that mismatched on an older build, re-run
      *> to MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. DBGSTART.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
000600 OBJECT-COMPUTER. ANY-COMPUTER.
000700 DATA DIVISION.
000800 WORKING-STORAGE SECTION.
000900 01  WS-NAME     PIC X(9).
001000 01  WS-CONT     PIC X(13).
001100 PROCEDURE DIVISION.
001200 DECLARATIVES.
001300 DBG-SECT SECTION.
001400     USE FOR DEBUGGING ON MAIN-SECT.
001500 DBG-PARA.
001600     MOVE DEBUG-NAME TO WS-NAME.
001700     MOVE DEBUG-CONTENTS TO WS-CONT.
001800     IF WS-NAME = "MAIN-SECT"
001900         DISPLAY "NAME OK"
002000     ELSE
002100         DISPLAY "NAME BAD".
002200     IF WS-CONT = "START PROGRAM"
002300         DISPLAY "CONTENTS OK"
002400     ELSE
002500         DISPLAY "CONTENTS BAD".
002600 END DECLARATIVES.
002700 MAIN-SECT SECTION.
002800 MAIN-PARA.
002900     DISPLAY "MAIN".
003000     EXIT PROGRAM.
       END PROGRAM DBGSTART.
      *>--- test
      *> id: pb5415_debug_start_program_first_execution_85
      *> rules: [1985-GR-XV.3.2.4-16]
      *> accept: [85]
      *> main: yes
      *>---
      *> kb/Work PB5415. §1985:XV.3.2.4 GR16: DEBUG-CONTENTS holds
      *> 'START PROGRAM' when "the first execution of the first
      *> nondeclarative procedure in the program causes the debugging
      *> section to be executed". A program called again in its
      *> last-used state does not execute that procedure for the first
      *> time, so the section for S1 still runs (each execution of S1)
      *> but DEBUG-CONTENTS stays spaces (GR11). After CANCEL the
      *> program is in its initial state, and its next execution of S1
      *> is the first again. Expected output, in order: the trigger
      *> with START PROGRAM, IN S1; the trigger with spaces, IN S1; the
      *> trigger with START PROGRAM again after CANCEL, IN S1. Why it
      *> can fail: START PROGRAM emitted in every activation's entry
      *> code names it on the second line too.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5415M.
       PROCEDURE DIVISION.
       M1.
           CALL "PB5415S".
           CALL "PB5415S".
           CANCEL "PB5415S".
           CALL "PB5415S".
           STOP RUN.
       END PROGRAM PB5415M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5415S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON S1.
       DBG-1.
           DISPLAY "[" DEBUG-NAME(1:2) "][" DEBUG-CONTENTS(1:13) "]".
       END DECLARATIVES.
       S1 SECTION.
       S1-P.
           DISPLAY "IN S1".
           EXIT PROGRAM.
       END PROGRAM PB5415S.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-17
      *> rules: [1985-GR-XV.3.2.4-17]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR17 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 1985 audit's
      *> drafts pass (a draft that mismatched on an older build, re-run
      *> to MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGALT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANYCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-NAME PIC X(6).
       01  W-CONT PIC X(6).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON PARA-A.
       DBG-1.
           MOVE DEBUG-NAME TO W-NAME.
           MOVE DEBUG-CONTENTS TO W-CONT.
           DISPLAY W-NAME " " W-CONT.
       END DECLARATIVES.
       MAIN SECTION.
       M-1.
           ALTER PARA-A TO PROCEED TO PARA-C.
           DISPLAY "END".
           EXIT PROGRAM.
       PARA-A.
           GO TO PARA-B.
       PARA-B.
           EXIT PROGRAM.
       PARA-C.
           EXIT PROGRAM.
       END PROGRAM DBGALT.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-18
      *> rules: [1985-GR-XV.3.2.4-18]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR18 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGGOTO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PASSES PIC 9 VALUE 0.
       01  LINE-1 PIC X(6) VALUE SPACES.
       01  LINE-2 PIC X(6) VALUE SPACES.
       01  LINE-3 PIC X(6) VALUE SPACES.
       01  CNT    PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON PARA-B.
       DBG-PARA.
           ADD 1 TO CNT.
           IF CNT = 1 MOVE DEBUG-LINE TO LINE-1.
           IF CNT = 2 MOVE DEBUG-LINE TO LINE-2.
           IF CNT = 3 MOVE DEBUG-LINE TO LINE-3.
           DISPLAY "[" DEBUG-NAME "] [" DEBUG-CONTENTS (1:12) "]".
       END DECLARATIVES.
       MAIN SECTION.
       PARA-A.
           ADD 1 TO PASSES.
           IF PASSES < 3
               GO TO PARA-B.
           GO TO PARA-B.
       PARA-X.
           DISPLAY "SKIPPED".
       PARA-B.
           IF PASSES < 3
               GO TO PARA-A.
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
       END PROGRAM DBGGOTO.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-19
      *> rules: [1985-GR-XV.3.2.4-19]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR19 (THE USE FOR DEBUGGING STATEMENT). An
      *> output test: the program must translate and run at 85 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 1985 audit's
      *> drafts pass (a draft that mismatched on an older build, re-run
      *> to MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> PB6853: the program fixes its collating sequence, ISO-SEQ (STANDARD-1), so every nonnumeric
      *> comparison, sort key and range below reads a place the program names, not the native one's.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGSRT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ WITH DEBUGGING MODE.
       OBJECT-COMPUTER. XYZ
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ.
       SPECIAL-NAMES.
           ALPHABET ISO-SEQ IS STANDARD-1.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SORT-FILE ASSIGN TO SORTWK.
       DATA DIVISION.
       FILE SECTION.
       SD  SORT-FILE.
       01  SR-REC.
           05 SR-KEY PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON SRT-IN SRT-OUT.
       DBG-1.
           IF DEBUG-NAME = "SRT-IN" AND DEBUG-CONTENTS = "SORT INPUT"
               DISPLAY "SRT-IN SORT INPUT"
           ELSE
               IF DEBUG-NAME = "SRT-OUT"
                  AND DEBUG-CONTENTS = "SORT OUTPUT"
                   DISPLAY "SRT-OUT SORT OUTPUT"
               ELSE
                   DISPLAY "WRONG".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-1.
           SORT SORT-FILE ON ASCENDING KEY SR-KEY
               INPUT PROCEDURE IS SRT-IN
               OUTPUT PROCEDURE IS SRT-OUT.
           DISPLAY "DONE".
           EXIT PROGRAM.
       SRT-IN SECTION.
       SRT-IN-1.
           MOVE "A" TO SR-KEY.
           RELEASE SR-REC.
       SRT-OUT SECTION.
       SRT-OUT-1.
           RETURN SORT-FILE AT END DISPLAY "EMPTY".
       END PROGRAM DBGSRT.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-2
      *> rules: [1985-GR-XV.3.2.4-2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:XV.3.2.4 GR2 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGFILE.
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
           DISPLAY "READ AFTER THE END, NO AT END PHRASE".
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
       END PROGRAM DBGFILE.
