      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XV_3_2_4-6
      *> rules: [1985-GR-XV.3.2.4-6]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR6 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANY-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-X PIC 9 VALUE 0.
       01  W-X-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-SEC SECTION.
           USE FOR DEBUGGING ON W-X.
       D-PAR.
           MOVE W-X TO W-X-E
           DISPLAY "DEBUG " W-X-E.
       END DECLARATIVES.
       MAIN-SEC SECTION.
       M-PAR.
           MOVE 5 TO W-X.
           MOVE W-X TO W-X-E
           DISPLAY "VALUE " W-X-E.
           EXIT PROGRAM.
       END PROGRAM DBGTST.
      *>--- test
      *> id: pb5801_debug_level66_target
      *> rules: [1985-GR-XV.3.2.4-6]
      *> accept: [85]
      *>---
      *> kb/Work PB5801 review R1-1. The target X66 is a level 66 entry
      *>   renaming G-X; no syntax rule of the statement excludes one.
      *>   §1985:XV.3.2.4 GR6 c: the section runs after "any other COBOL
      *>   statement that explicitly references and causes the content of the
      *>   data item referenced by identifier-1 to be changed".
      *> DERIVATION. DISPLAY G-X changes nothing: A ABC. MOVE "XYZ" TO X66
      *>   references X66 and changes it: the section runs, DEBUG-NAME X66.
      *>   DISPLAY X66 (1:2) changes nothing: B XY. MOVE "QQQ" TO G-X changes
      *>   the same storage but references G-X, not identifier-1: no run.
      *>   C QQQ. Fails if a reference through the alias is read as one to
      *>   G-X (the section never ran), or a reference to G-X as one to X66.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5801DB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. X WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           02  G-X PIC X(3) VALUE "ABC".
       66  X66 RENAMES G-X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON X66.
       D1P.
           DISPLAY "DBG " DEBUG-NAME.
       END DECLARATIVES.
       M SECTION.
       P1.
           DISPLAY "A " G-X.
           MOVE "XYZ" TO X66.
           DISPLAY "B " X66 (1:2).
           MOVE "QQQ" TO G-X.
           DISPLAY "C " G-X.
           EXIT PROGRAM.
       END PROGRAM PB5801DB.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-7
      *> rules: [1985-GR-XV.3.2.4-7]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR7 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XCOMP WITH DEBUGGING MODE.
       OBJECT-COMPUTER. XCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CNT PIC 9 VALUE 0.
       01 W-A PIC 99 VALUE 1.
       01  W-A-E PIC Z9.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON P1.
       DBG-PARA.
           DISPLAY "DEBUG P1".
       DBG-A SECTION.
           USE FOR DEBUGGING ON ALL REFERENCES OF W-A.
       DBG-A-PARA.
           MOVE W-A TO W-A-E
           DISPLAY "DEBUG W-A " W-A-E.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           ADD W-A W-A TO W-A.
           DISPLAY "ADDED".
           IF CNT = 0 MOVE 4 TO W-A MOVE 5 TO W-A.
           DISPLAY "MOVED".
           PERFORM P1 3 TIMES.
           EXIT PROGRAM.
       P1.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "P1 " CNT-E.
       END PROGRAM DBGT.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-8
      *> rules: [1985-GR-XV.3.2.4-8]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR8 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from the confirmation pass's redraft (WEAK
      *> original) by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGCD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANYCOMP WITH DEBUGGING MODE.
       OBJECT-COMPUTER. ANYCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-MSG PIC X(5) VALUE "HELLO".
       COMMUNICATION SECTION.
       CD CD-IN FOR INPUT
           SYMBOLIC QUEUE IS IN-QUEUE
           MESSAGE COUNT IS IN-COUNT.
       CD CD-OUT FOR OUTPUT
           DESTINATION COUNT IS OUT-COUNT
           TEXT LENGTH IS OUT-LENGTH
           SYMBOLIC DESTINATION IS OUT-DEST.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-CD SECTION.
           USE FOR DEBUGGING ON CD-IN.
       DBG-PARA.
           DISPLAY "DEBUG CD-IN".
       DBG-CDO SECTION.
           USE FOR DEBUGGING ON CD-OUT.
       DBG-PARA-O.
           DISPLAY "DEBUG CD-OUT".
       END DECLARATIVES.
       MAIN-LOGIC SECTION.
       MAIN-PARA.
           MOVE "QUEUE1" TO IN-QUEUE.
           ENABLE INPUT CD-IN.
           DISPLAY "ENABLED".
           ACCEPT CD-IN MESSAGE COUNT.
           DISPLAY "COUNTED".
           DISABLE INPUT CD-IN.
           DISPLAY "DISABLED".
           MOVE 1 TO OUT-COUNT.
           MOVE 5 TO OUT-LENGTH.
           MOVE "DEST1" TO OUT-DEST.
           SEND CD-OUT FROM W-MSG WITH EMI.
           DISPLAY "SENT".
           EXIT PROGRAM.
       END PROGRAM DBGCD.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-9
      *> rules: [1985-GR-XV.3.2.4-9]
      *> accept: [85]
      *>---
      *> §1985:XV.3.2.4 GR9 (THE USE FOR DEBUGGING STATEMENT). An output
      *> test: the program must translate and run at 85 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the 1985 audit's
      *> drafts pass (a draft that mismatched on an older build, re-run
      *> to MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGQUAL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANSI-85 WITH DEBUGGING MODE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE FOR DEBUGGING ON S2.
       D1-P.
           DISPLAY "DEBUG S2".
       END DECLARATIVES.
       S1 SECTION.
       S1-P.
           DISPLAY "START".
           GO TO P2 OF S2.
       S2 SECTION.
       P1.
           DISPLAY "P1".
       P2.
           DISPLAY "P2".
           EXIT PROGRAM.
       END PROGRAM DBGQUAL.
      *>--- test
      *> id: 1985-SR-XV_3_2_3-1
      *> rules: [1985-SR-XV.3.2.3-1]
      *>---
      *> §1985:XV.3.2.3 SR1: "Debugging section(s), if specified, must
      *> appear together immediately after the DECLARATIVES header."
      *> The debugging section S2 follows S1, a USE AFTER STANDARD
      *> ERROR section, so it is not immediately after the header.
      *> WITH DEBUGGING MODE is specified, so the USE FOR DEBUGGING
      *> statements are compiled (§1985:XV.2.1.3 GR1). A refusal at
      *> 85 (COBOL6948): a compiler that accepts it fails (kb/Work
      *> PB5081).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. N5081S1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. ANY-COMPUTER WITH DEBUGGING MODE.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F1 ASSIGN TO "N5081S1".
       DATA DIVISION.
       FILE SECTION.
       FD  F1.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       DECLARATIVES.
       S1 SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       S1-P.
           EXIT.
       S2 SECTION.
           USE FOR DEBUGGING ON MAIN-PARA.
       S2-P.
           EXIT.
       END DECLARATIVES.
       MAIN-SECT SECTION.
       MAIN-PARA.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XV_3_2_3-10
      *> rules: [1985-SR-XV.3.2.3-10]
      *> portable: unverified
      *>---
      *> §1985:XV.3.2.3 SR10 (THE USE FOR DEBUGGING STATEMENT). A
      *> refusal: the rule forbids line 14 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6334 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XCOMP WITH DEBUGGING MODE.
       OBJECT-COMPUTER. XCOMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  ELEM PIC X OCCURS 3 TIMES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON ELEM (1).
       DBG-PARA.
           DISPLAY "D".
       END DECLARATIVES.
       MAIN-SEC SECTION.
       P1.
           MOVE "A" TO ELEM (1).
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XV_3_2_3-11
      *> rules: [1985-SR-XV.3.2.3-11]
      *> portable: unverified
      *>---
      *> §1985:XV.3.2.3 SR11 (THE USE FOR DEBUGGING STATEMENT). A
      *> refusal: the rule forbids line 18 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6442 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGTST.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(30).
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON P.
       DBG-1.
           MOVE DEBUG-ITEM TO W.
       END DECLARATIVES.
       MAIN SECTION.
       P.
           MOVE DEBUG-ITEM TO W.
           DISPLAY "OK".
           STOP RUN.
      *>--- test
      *> id: pb5297-debug-sub-refmod-85
      *> rules: [1985-SR-XV.3.2.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5297. §1985:XV.3.2.3 SR11: "References to the
      *> special register DEBUG-ITEM are restricted to references from
      *> within a debugging section". DEBUG-SUB-1 is a member of
      *> DEBUG-ITEM, and here it is the leftmost position of a
      *> reference modifier in paragraph P, outside the debugging
      *> section: refused at 85
      *> with COBOL6442, as MOVE DEBUG-SUB-1 TO W there is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5297R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB VALUE "ABCDEFGHI".
           05 TE PIC X OCCURS 9.
       01  W PIC X(9) VALUE "ABCDEFGHI".
       01  V PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON P.
       DBG-1.
           DISPLAY "D".
       END DECLARATIVES.
       MAIN SECTION.
       P.
           MOVE W (DEBUG-SUB-1:1) TO V.
           DISPLAY "END".
           STOP RUN.
      *>--- test
      *> id: pb5297-debug-sub-subscript-85
      *> rules: [1985-SR-XV.3.2.3-11]
      *> portable: unverified
      *>---
      *> kb/Work PB5297. §1985:XV.3.2.3 SR11: "References to the
      *> special register DEBUG-ITEM are restricted to references from
      *> within a debugging section". DEBUG-SUB-1 is a member of
      *> DEBUG-ITEM, and here it is written as a subscript
      *> in paragraph P, outside the debugging section: refused at 85
      *> with COBOL6442, as MOVE DEBUG-SUB-1 TO W there is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5297S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. COMPUTER-1 WITH DEBUGGING MODE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB VALUE "ABCDEFGHI".
           05 TE PIC X OCCURS 9.
       01  W PIC X(9) VALUE "ABCDEFGHI".
       01  V PIC X.
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG SECTION.
           USE FOR DEBUGGING ON P.
       DBG-1.
           DISPLAY "D".
       END DECLARATIVES.
       MAIN SECTION.
       P.
           MOVE "A" TO TE (DEBUG-SUB-1).
           DISPLAY "END".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-XV_3_2_3-12
      *> rules: [1985-SR-XV.3.2.3-12]
      *> portable: unverified
      *>---
      *> §1985:XV.3.2.3 SR12 (THE USE FOR DEBUGGING STATEMENT). A
      *> refusal: the rule forbids line 12 of the program below, and
      *> WiseOwl refuses it at 85 with COBOL6334 there; a compiler that
      *> accepts it fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000010 IDENTIFICATION DIVISION.
000020 PROGRAM-ID. DBGRM.
000030 ENVIRONMENT DIVISION.
000040 CONFIGURATION SECTION.
000050 SOURCE-COMPUTER. XYZ WITH DEBUGGING MODE.
000060 DATA DIVISION.
000070 WORKING-STORAGE SECTION.
000080 01  WS-A PIC X(4) VALUE "ABCD".
000090 PROCEDURE DIVISION.
000100 DECLARATIVES.
000110 DBG SECTION.
000120     USE FOR DEBUGGING ON WS-A (1:2).
000130 DBG-PARA.
000140     DISPLAY "DEBUG".
000150 END DECLARATIVES.
000160 MAIN-SECT SECTION.
000170 MAIN-PARA.
000180     MOVE "WXYZ" TO WS-A.
000190     STOP RUN.
      *>--- test
      *> id: 1985-GR-XV_3_2_4-1-nondeclarative-reference
      *> rules: [1985-SR-XV.3.2.3-2]
      *> flag: {kind: syntax, at: [85]}
      *> control: 1985-GR-XV_3_2_4-1
      *> portable: unverified
      *>---
      *> §1985:XV.3.2.3 SR2: "Except in the USE FOR DEBUGGING statement itself, there must be no reference to any non-declarative procedure within the debugging section." The line whose sequence number area reads
      *> << names MAIN-PARA, a non-declarative procedure, in a PERFORM
      *> within the debugging section: the violation. Its control
      *> 1985-GR-XV_3_2_4-1 performs the declarative procedure ERR-PARA there.
      *> WiseOwl compiles it and warns (COBOL2375, docs/CONFORMANCE.md
      *> D-DECLREF; kb/Work PB4995, PB5461).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DBGGR1F.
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
       PROCEDURE DIVISION.
       DECLARATIVES.
       DBG-SECT SECTION.
           USE FOR DEBUGGING ON ERR-PARA MAIN-PARA WATCHED.
       DBG-PARA.
           ADD 1 TO CNT.
           DISPLAY "DEBUG " CNT " [" DEBUG-NAME "]".
           IF CNT = 1
               MOVE "X" TO WATCHED
<<             PERFORM MAIN-PARA.
       ERR-SECT SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON F1.
       ERR-PARA.
           DISPLAY "ERR-PARA".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-PARA.
           DISPLAY "MAIN " WATCHED.
           MOVE "Y" TO WATCHED.
           STOP RUN.
