      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-III_2-p171
      *> rules: [1985-GR-III.2-p171]
      *> portable: unverified
      *>---
      *> §1985:III.2 p171 ((section preamble)). A refusal: the rule
      *> forbids line 16 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1692 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p171: the merge file can be used only by the merge
      * function; OPEN of the SD file-name is refused.
      * Control: p171_merge_file_control.cob (MERGE uses it).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P171R.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT MF ASSIGN TO "p171.wrk".
       DATA DIVISION.
       FILE SECTION.
       SD  MF.
       01  MF-R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN INPUT MF.
           DISPLAY "P171R ACCEPTED".
           STOP RUN.
      *>--- test
      *> id: 1985-GR-III_2-p180
      *> rules: [1985-GR-III.2-p180]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The program reads a place in the
      *> collating sequence (FUNCTION ORD) and fixes none: without a
      *> PROGRAM COLLATING SEQUENCE clause "the program collating
      *> sequence is the native collating sequence" (§1985:VI.4.4.4
      *> GR6), which the implementor defines, so the value read (and
      *> the order, where the function compares) is the implementor's
      *> and no portable program observes it. FUNCTION ORD returns "the
      *> ordinal position of argument-1 in the collating sequence for
      *> the program" (§1989:A.2.31.4 RV1). No portable program
      *> observes the expected lines, so the test stays out of the
      *> portable suite and WiseOwl alone runs it.
      *> §1985:III.2 p180 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-03.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985 III.2 p180: with no PROGRAM COLLATING SEQUENCE clause a
      * nonnumeric comparison uses the native collating sequence. The
      * comparisons agree with the native ordinal positions (ORD),
      * and with an explicit NATIVE alphabet as program sequence
      * (p180_native_collating_explicit.cob prints the same lines).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P180.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  C1 PIC X VALUE "1".
       01  C2 PIC X VALUE "A".
       01  C3 PIC X VALUE "a".
       01  C4 PIC X VALUE " ".
       01  OKS PIC 9 VALUE 0.
       01  OKS-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C1 < C2 DISPLAY "1<A" ELSE DISPLAY "1>=A".
           IF C2 < C3 DISPLAY "A<a" ELSE DISPLAY "A>=a".
           IF C4 < C1 DISPLAY "SP<1" ELSE DISPLAY "SP>=1".
           IF C1 < C2 AND FUNCTION ORD (C1) < FUNCTION ORD (C2)
               ADD 1 TO OKS.
           IF C1 NOT < C2 AND FUNCTION ORD (C1) NOT < FUNCTION ORD (C2)
               ADD 1 TO OKS.
           IF C2 < C3 AND FUNCTION ORD (C2) < FUNCTION ORD (C3)
               ADD 1 TO OKS.
           IF C2 NOT < C3 AND FUNCTION ORD (C2) NOT < FUNCTION ORD (C3)
               ADD 1 TO OKS.
           IF OKS = 2
               DISPLAY "P180 OK"
           ELSE
               MOVE OKS TO OKS-E
               DISPLAY "P180 FAIL " OKS-E.
           EXIT PROGRAM.
       END PROGRAM P180.
      *>--- test
      *> id: 1985-GR-III_2-p19
      *> rules: [1985-GR-III.2-p19]
      *> accept: [85]
      *>---
      *> §1985:III.2 p19 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p19: the bottom margin is an empty area after
      * the page body. LINAGE 2 LINES AT BOTTOM 2: two records fill
      * the body, the third starts page 2; lines 3 and 4 of page 1
      * are empty. Expect: L1 X / L2 Y / L3 EMPTY / L4 EMPTY / L5 Z
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P19BM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0C SYM-X0D
               ARE 11 13 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "P19BM.TXT".
           SELECT CHK ASSIGN TO "P19BM.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT LINAGE IS 2 LINES LINES AT BOTTOM 2.
       01  PRT-REC PIC X.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LN   PIC 99    VALUE 0.
       01  WS-LINE PIC X(10) VALUE SPACES.
       01  WS-LN-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT PRT.
           MOVE "X" TO PRT-REC.
           WRITE PRT-REC BEFORE ADVANCING 1 LINE.
           MOVE "Y" TO PRT-REC.
           WRITE PRT-REC BEFORE ADVANCING 1 LINE.
           MOVE "Z" TO PRT-REC.
           WRITE PRT-REC BEFORE ADVANCING 1 LINE.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y" OR WS-LN > 4
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           IF WS-I > 0 PERFORM SHOW-LINE.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC = SYM-X0C
                   DISPLAY "FORMFEED"
               ELSE
                   IF CHK-REC NOT = SYM-X0D
                       ADD 1 TO WS-I
                       MOVE CHK-REC TO WS-LINE (WS-I:1)
                   END-IF
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-LN
           IF WS-LINE = SPACES
               MOVE WS-LN TO WS-LN-E
               DISPLAY "L" WS-LN-E " EMPTY"
           ELSE
               MOVE WS-LN TO WS-LN-E
               DISPLAY "L" WS-LN-E " " WS-LINE (1:WS-I)
           END-IF
           MOVE SPACES TO WS-LINE
           MOVE 0 TO WS-I.
       END PROGRAM P19BM.
      *>--- test
      *> id: 1985-GR-III_2-p205
      *> rules: [1985-GR-III.2-p205]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> §1985:III.2 p205 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P205OUTM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P205.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RES PIC X(40) VALUE SPACES.
       PROCEDURE DIVISION.
       P-MAIN.
      *    OUTPUT MODE: OPEN OUTPUT, WRITE SUCCEEDS
           OPEN OUTPUT F.
           MOVE "AAAA" TO R.
           WRITE R.
           MOVE FS TO RES(1:2).
      *    CLOSE REEL LEAVES THE FILE IN OUTPUT MODE
           CLOSE F REEL.
           MOVE FS TO RES(4:2).
           MOVE "BBBB" TO R.
           WRITE R.
           MOVE FS TO RES(7:2).
           CLOSE F.
           MOVE FS TO RES(10:2).
      *    AFTER CLOSE WITHOUT REEL: NOT IN OUTPUT MODE
           WRITE R.
           MOVE FS TO RES(13:2).
      *    EXTEND IS ALSO OUTPUT MODE
           OPEN EXTEND F.
           MOVE "CCCC" TO R.
           WRITE R.
           MOVE FS TO RES(16:2).
           CLOSE F.
           MOVE FS TO RES(19:2).
           DISPLAY "P205 " RES.
           IF RES = "00 07 00 00 48 00 00"
               DISPLAY "P205 OK"
           ELSE
               DISPLAY "P205 FAIL".
           EXIT PROGRAM.
       END PROGRAM P205OUTM.
      *>--- test
      *> id: 1985-GR-III_2-p205-use-85
      *> rules: [1985-GR-III.2-p205]
      *> accept: [85]
      *>---
      *> §1985:VII.1.3.5: "the implementor determines what action is
      *> taken"
      *> §1985:VII.1.3.5: "The execution of a WRITE statement is
      *> attempted on a file not open in the output"
      *> A WRITE continues an output file after CLOSE REEL; EXTEND
      *> appends; a WRITE after CLOSE ends 48. The CLOSE REEL shows
      *> only its status class, 0: it is 07 on a non-reel/unit medium
      *> and 00 on a reel/unit one (§1985:VII.1.3.5, "the referenced
      *> file is on a non-reel/unit medium"), and which medium the
      *> ASSIGN literal names is the implementor's (§1985:VII.2.3.4
      *> GR3).
      *> Sibling of the withdrawn 1985-GR-III_2-p205 (kb/Work PB6880,
      *> PB6883, PB6888): the critical I-O status is displayed inside
      *> a USE procedure that ends the run unit by STOP RUN, so the
      *> implementor action after a critical status (§1985:VII.1.3.5)
      *> has nothing left to decide.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P205OUTU.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P205U.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  R PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  RES PIC X(40) VALUE SPACES.
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER STANDARD EXCEPTION PROCEDURE ON F.
       D1P.
           DISPLAY "USE " FS.
           EXIT PROGRAM.
       END DECLARATIVES.
       P-MAIN SECTION.
       P-MAIN-1.
           OPEN OUTPUT F.
           MOVE "AAAA" TO R.
           WRITE R.
           MOVE FS TO RES(1:2).
           CLOSE F REEL.
           MOVE FS(1:1) TO RES(4:1).
           MOVE "BBBB" TO R.
           WRITE R.
           MOVE FS TO RES(7:2).
           CLOSE F.
           MOVE FS TO RES(10:2).
           OPEN EXTEND F.
           MOVE "CCCC" TO R.
           WRITE R.
           MOVE FS TO RES(13:2).
           CLOSE F.
           MOVE FS TO RES(16:2).
           DISPLAY "P205 " RES.
           WRITE R.
           DISPLAY "UNREACHED".
           EXIT PROGRAM.
       END PROGRAM P205OUTU.
      *>--- test
      *> id: 1985-GR-III_2-p219
      *> rules: [1985-GR-III.2-p219]
      *> accept: [85]
      *>---
      *> §1985:III.2 p219 ((section preamble)). A self-checking output
      *> test: "A device dependent concept defined by the implementor".
      *> WiseOwl COBOL defines the physical page of a sequential file
      *> by the determination docs/conformance/7/DOC-A.1-130.md: a page
      *> boundary is a form feed, and WRITE ... AFTER ADVANCING PAGE
      *> presents its record on the next physical page
      *> (§1985:VII.4.7.4 GR16h), after one. The program reads its file
      *> back one byte per record (DOC-A.1-146) and prints PASS only
      *> when one form feed separates AAA (page 1) from BBB (page 2);
      *> any other medium layout prints FAIL with what it found.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P219PG.
      * 1985 III.2 p219: the physical page is a device dependent
      * concept defined by the implementor. WiseOwl COBOL's physical
      * page (docs/conformance DOC-A.1-130): a page boundary on a
      * sequential file is a form feed, and WRITE ... AFTER ADVANCING
      * PAGE (VII.4.7.4 GR16h) presents its record on the next
      * physical page, after a form feed. The file is read back one
      * byte per record (DOC-A.1-146: a fixed-length record
      * sequential READ takes the next integer-1 bytes) and checked.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS FORM-FEED-CHAR IS 13.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PFILE ASSIGN TO "p219pg.txt".
           SELECT BFILE ASSIGN TO "p219pg.txt".
       DATA DIVISION.
       FILE SECTION.
       FD PFILE.
       01 PREC PIC X(3).
       FD BFILE.
       01 BREC PIC X.
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC X VALUE "N".
       01 N-BYTES PIC 99 VALUE 0.
       01 BUF PIC X(30) VALUE SPACES.
       01 N-FF PIC 99 VALUE 0.
       01 N-AAA PIC 99 VALUE 0.
       01 N-BEFORE PIC 99 VALUE 0.
       01 AFTER-FF PIC X(3) VALUE SPACES.
       01  N-FF-E PIC Z9.
       01  N-AAA-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT PFILE.
           MOVE "AAA" TO PREC.
           WRITE PREC AFTER ADVANCING 1 LINE.
           MOVE "BBB" TO PREC.
           WRITE PREC AFTER ADVANCING PAGE.
           CLOSE PFILE.
           OPEN INPUT BFILE.
           PERFORM READ-ONE UNTIL EOF-SW = "Y".
           CLOSE BFILE.
           INSPECT BUF TALLYING N-FF FOR ALL FORM-FEED-CHAR.
           INSPECT BUF TALLYING N-AAA FOR ALL "AAA"
               BEFORE INITIAL FORM-FEED-CHAR.
           INSPECT BUF TALLYING N-BEFORE FOR CHARACTERS
               BEFORE INITIAL FORM-FEED-CHAR.
           IF N-FF = 1 AND N-AAA = 1 AND N-BEFORE < 26
               MOVE BUF (N-BEFORE + 2 : 3) TO AFTER-FF.
           IF N-FF = 1 AND N-AAA = 1 AND AFTER-FF = "BBB"
               DISPLAY "PHYSICAL-PAGE PASS"
           ELSE
               MOVE N-FF TO N-FF-E
               MOVE N-AAA TO N-AAA-E
               DISPLAY "PHYSICAL-PAGE FAIL FF=" N-FF-E " AAA=" N-AAA-E
                   " AFTER=" AFTER-FF.
           EXIT PROGRAM.
       READ-ONE.
           READ BFILE AT END MOVE "Y" TO EOF-SW.
           IF EOF-SW = "N"
               ADD 1 TO N-BYTES
               IF N-BYTES < 31
                   MOVE BREC TO BUF (N-BYTES : 1).
       END PROGRAM P219PG.
      *>--- test
      *> id: 1985-GR-III_2-p223
      *> rules: [1985-GR-III.2-p223]
      *> portable: unverified
      *>---
      *> §1985:III.2 p223 ((section preamble)). A refusal: the rule
      *> forbids line 33 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL2519 there; a compiler that accepts it fails.
      *> Placed from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *>--- conformance-case
      *> id: pb5806-group-indicate-no-column-85
      *> rules: [1985-SR-XIII.3.13.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5806. §1985:XIII.3.13.3 SR1: "The GROUP INDICATE clause
      *> must only be specified in a detail report group entry that defines
      *> a printable item", and §1985:III.2 defines the printable item as an
      *> elementary report entry that "contains a COLUMN NUMBER clause, a
      *> PICTURE clause, and a SOURCE, SUM, or VALUE clause". The entry
      *> PIC ZZ9 SOURCE WB GROUP INDICATE has no COLUMN clause: refused at
      *> this edition as at the later ones. Table 1 (§1985:XIII.3.9.3 SR11)
      *> lists the combination as permissible, which is necessary and not
      *> sufficient: every syntax rule binds the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5806A.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "pb5806a.rpt".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS R1.
       WORKING-STORAGE SECTION.
       01 WA PIC X(3) VALUE "AAA".
       01 WB PIC 999 VALUE 7.
       REPORT SECTION.
       RD R1.
       01 D1 TYPE IS DETAIL.
           03 LINE NUMBER IS PLUS 1.
               05 COLUMN NUMBER IS 2 PIC X(3) SOURCE WA.
               05 PIC ZZ9 SOURCE WB GROUP INDICATE.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT RPF.
           INITIATE R1.
           GENERATE D1.
           TERMINATE R1.
           CLOSE RPF.
           STOP RUN.
      *>--- test
      *> id: 1985-GR-III_2-p229
      *> rules: [1985-GR-III.2-p229]
      *> accept: [85]
      *>---
      *> §1985:III.2 p229 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P229PSTX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 99 VALUE 0.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
           REPLACE ==BUMP   THE
      * A COMMENT LINE INSIDE PSEUDO-TEXT
                     COUNT== BY ==ADD 1 TO N
      * ANOTHER COMMENT LINE INSIDE PSEUDO-TEXT
                     == ==GONE== BY ====.
       P-MAIN.
           BUMP THE COUNT.
           BUMP
           THE COUNT.
           GONE
           IF N = 2
               DISPLAY "P229 OK"
           ELSE
               MOVE N TO N-E
               DISPLAY "P229 FAIL " N-E.
           EXIT PROGRAM.
       END PROGRAM P229PSTX.
      *>--- test
      *> id: 1985-GR-III_2-p235
      *> rules: [1985-GR-III.2-p235, 1985-GR-III.2-p291, 1985-GR-III.2-p303, 1985-GR-III.2-p314, 1985-GR-III.2-p38, 1985-GR-III.2-p78]
      *> accept: [85]
      *> files: [mcs.json]
      *>---
      *> §1985:III.2 p235; §1985:III.2 p291; §1985:III.2 p303;
      *> §1985:III.2 p314; §1985:III.2 p38; §1985:III.2 p78 ((section
      *> preamble)). An output test: the program must translate and run
      *> at 85 and DISPLAY exactly the lines its .out holds, the outcome
      *> the rule requires. Placed from written and run by the PB5453
      *> reader of lineage-reads-1985/g-99.json by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. COMMS.
      * 1985 III.2 glossary terms of the Communication module, shown
      * through this MCS (mcs.json beside the program):
      *  p235 queue: messages awaiting processing (count falls on RECEIVE)
      *  p303 sub-queue: a hierarchical division of a queue
      *  p291 source: the symbolic identification of the originator
      *  p78  destination: the symbolic identification of the receiver
      *  p314 terminal: originator of a transmission to a queue, or
      *       receiver of one from a queue
      *  p38  communication device: sends to and receives from the MCS
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W12 PIC X(12).
       01 T-H PIC X(5) VALUE "HELLO".
       01 T-R PIC X(5) VALUE "REPLY".
       01 FAILS PIC 99 VALUE 0.
       01  FAILS-E PIC Z9.
       01  MC-E PIC ZZZZZ9.
       COMMUNICATION SECTION.
       CD CIN FOR INPUT
           SYMBOLIC QUEUE IS Q
           SYMBOLIC SUB-QUEUE-1 IS S1
           SYMBOLIC SUB-QUEUE-2 IS S2
           SYMBOLIC SUB-QUEUE-3 IS S3
           MESSAGE DATE IS MD
           MESSAGE TIME IS MT
           SYMBOLIC SOURCE IS SRC
           TEXT LENGTH IS TL
           END KEY IS EK
           STATUS KEY IS SK
           MESSAGE COUNT IS MC.
       CD COUT FOR OUTPUT
           DESTINATION COUNT IS DC
           TEXT LENGTH IS OL
           STATUS KEY IS OK
           DESTINATION TABLE OCCURS 2 TIMES
           ERROR KEY IS OE
           SYMBOLIC DESTINATION IS OD.
       CD CIO FOR I-O
           MESSAGE DATE IS XD
           MESSAGE TIME IS XT
           SYMBOLIC TERMINAL IS TN
           TEXT LENGTH IS XL
           END KEY IS XE
           STATUS KEY IS XK.
       PROCEDURE DIVISION.
       MAIN.
      * p235: two messages await processing in Q1; one received leaves 1
           MOVE "Q1" TO Q.
           MOVE SPACES TO S1 S2 S3.
           ACCEPT CIN MESSAGE COUNT.
           MOVE MC TO MC-E
           DISPLAY "QUEUE COUNT " MC-E " " SK.
           IF MC NOT = 2 ADD 1 TO FAILS.
           MOVE SPACES TO W12.
           RECEIVE CIN MESSAGE INTO W12.
           DISPLAY "RECV1 [" W12 "] [" S1 "] " SRC " " SK.
           IF W12 NOT = "MSG-A" ADD 1 TO FAILS.
      * p303: the receive names the sub-queue it came from
           IF S1 NOT = "SA" ADD 1 TO FAILS.
      * p291: the originator's symbolic identification
           IF SRC NOT = "SRC1" ADD 1 TO FAILS.
           MOVE SPACES TO S1.
           ACCEPT CIN MESSAGE COUNT.
           MOVE MC TO MC-E
           DISPLAY "QUEUE COUNT " MC-E.
           IF MC NOT = 1 ADD 1 TO FAILS.
      * p303: each sub-queue is counted on its own
           MOVE "SA" TO S1.
           ACCEPT CIN MESSAGE COUNT.
           MOVE MC TO MC-E
           DISPLAY "SUBQ SA " MC-E.
           IF MC NOT = 0 ADD 1 TO FAILS.
           MOVE "SB" TO S1.
           ACCEPT CIN MESSAGE COUNT.
           MOVE MC TO MC-E
           DISPLAY "SUBQ SB " MC-E.
           IF MC NOT = 1 ADD 1 TO FAILS.
           MOVE SPACES TO W12.
           RECEIVE CIN MESSAGE INTO W12.
           DISPLAY "RECV2 [" W12 "] [" S1 "] " SRC.
           IF W12 NOT = "MSG-B" OR SRC NOT = "SRC2"
               ADD 1 TO FAILS.
      * p78: the destination LOOP names the receiver; it feeds HOLD
           MOVE 1 TO DC.
           MOVE "LOOP" TO OD (1).
           MOVE 5 TO OL.
           SEND COUT FROM T-H WITH EMI.
           DISPLAY "SEND LOOP " OK " " OE (1).
           IF OK NOT = "00" ADD 1 TO FAILS.
           MOVE "HOLD" TO Q.
           MOVE SPACES TO S1 W12.
           RECEIVE CIN MESSAGE INTO W12.
           DISPLAY "HOLD [" W12 "] " SRC.
           IF W12 NOT = "HELLO" OR SRC NOT = "LOOPSRC"
               ADD 1 TO FAILS.
      * p78: a name the MCS does not know identifies no receiver
           MOVE "NOPE" TO OD (1).
           SEND COUT FROM T-H WITH EMI.
           DISPLAY "SEND NOPE " OK " " OE (1).
           IF OK NOT = "20" OR OE (1) NOT = "1" ADD 1 TO FAILS.
      * p314/p38: TERM1 originated a message to the program ...
           MOVE "TERM1" TO TN.
           MOVE SPACES TO W12.
           RECEIVE CIO MESSAGE INTO W12.
           DISPLAY "TERM [" W12 "] " XK.
           IF W12 NOT = "FROM-TERM" OR XK NOT = "00"
               ADD 1 TO FAILS.
      * ... and receives one (appended to TERM1.out)
           MOVE 5 TO XL.
           SEND CIO FROM T-R WITH EMI.
           DISPLAY "TERM SEND " XK.
           IF XK NOT = "00" ADD 1 TO FAILS.
      * p38: the device DEV receives a message (appended to DEV.out)
           MOVE "DEV" TO OD (1).
           MOVE 5 TO OL.
           SEND COUT FROM T-H WITH EMI.
           DISPLAY "SEND DEV " OK " " OE (1).
           IF OK NOT = "00" ADD 1 TO FAILS.
           IF FAILS = 0
               DISPLAY "COMMS PASS"
           ELSE
               MOVE FAILS TO FAILS-E
               DISPLAY "COMMS FAIL " FAILS-E.
           EXIT PROGRAM.
       END PROGRAM COMMS.
      *>--- test
      *> id: 1985-GR-III_2-p239
      *> rules: [1985-GR-III.2-p239]
      *> accept: [85]
      *>---
      *> §1985:III.2 p239 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-04.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P239RARE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "P239.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS
               DEPENDING ON L.
       01  R PIC X(20).
       WORKING-STORAGE SECTION.
       01  FS PIC XX.
       01  L PIC 99.
       01  W PIC X(20).
       01  RES PIC X(30) VALUE SPACES.
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT F.
           MOVE "ABCDEFGHIJKLMNOPQRST" TO R.
           MOVE 5 TO L.
           WRITE R.
           MOVE 12 TO L.
           WRITE R.
           CLOSE F.
           MOVE 0 TO L.
           OPEN INPUT F.
           MOVE ALL "*" TO W.
           READ F INTO W AT END MOVE "EOF" TO RES.
           MOVE L TO RES(1:2).
           MOVE W(1:8) TO RES(4:8).
           MOVE ALL "*" TO W.
           READ F INTO W AT END MOVE "EOF" TO RES.
           MOVE L TO RES(13:2).
           MOVE W(1:14) TO RES(16:14).
           CLOSE F.
           DISPLAY "P239 " RES.
           IF RES = "05 ABCDE    12 ABCDEFGHIJKL  "
               DISPLAY "P239 OK"
           ELSE
               DISPLAY "P239 FAIL".
           EXIT PROGRAM.
       END PROGRAM P239RARE.
      *>--- test
      *> id: 1985-GR-III_2-p24
      *> rules: [1985-GR-III.2-p24]
      *> accept: [85]
      *>---
      *> §1985:III.2 p24 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-01.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * 1985-GR-III.2-p24: a character position holds one DISPLAY
      * character: a group of X(3) and 9(2) DISPLAY spans five.
      * Expect: LEN 5 OK
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P24CP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A   PIC X(3) VALUE "ABC".
           05  B   PIC 9(2) VALUE 12.
       01  L   PIC 99.
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
           COMPUTE L = FUNCTION LENGTH (G).
           IF L = 5 AND G = "ABC12"
               MOVE L TO L-E
               DISPLAY "LEN " L-E " OK"
           ELSE
               MOVE L TO L-E
               DISPLAY "LEN " L-E " BAD"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM P24CP.
      *>--- test
      *> id: 1985-GR-III_2-p244
      *> rules: [1985-GR-III.2-p244]
      *> accept: [85]
      *>---
      *> §1985:III.2 p244 ((section preamble)). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the PB5453 reader of
      *> lineage-reads-1985/g-99.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * Probe for 1985-GR-III.2-p244 (record number = ordinal number
      * of a record in a sequential file) as READ GR4 uses it:
      * records come back in ascending record number (write order).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. RECNUM.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "RECNUM.DAT"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(1).
       WORKING-STORAGE SECTION.
       01  GOT PIC X(3) VALUE SPACES.
       01  N   PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           OPEN OUTPUT F.
           MOVE "C" TO F-REC. WRITE F-REC.
           MOVE "A" TO F-REC. WRITE F-REC.
           MOVE "B" TO F-REC. WRITE F-REC.
           CLOSE F.
           OPEN INPUT F.
           PERFORM 3 TIMES
               READ F AT END MOVE "?" TO F-REC END-READ
               ADD 1 TO N
               MOVE F-REC TO GOT (N:1)
           END-PERFORM.
           CLOSE F.
           IF GOT = "CAB"
               DISPLAY "PASS RECNUM " GOT
           ELSE
               DISPLAY "FAIL RECNUM " GOT
           END-IF.
           EXIT PROGRAM.
       END PROGRAM RECNUM.
