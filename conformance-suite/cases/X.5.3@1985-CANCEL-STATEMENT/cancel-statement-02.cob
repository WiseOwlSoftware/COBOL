      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_5_3_4-1
      *> rules: [1985-GR-X.5.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:X.5.3.4 GR1 (THE CANCEL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-NAME PIC X(4) VALUE "SUBP".
       PROCEDURE DIVISION.
       P1.
           CALL "SUBP".
           CALL "SUBP".
           CANCEL WS-NAME.
           CALL "SUBP".
           EXIT PROGRAM.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       S1.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "CNT=" CNT-E.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: g85_f02_08
      *> rules: [1985-GR-X.5.3.4-10]
      *> accept: [85]
      *>---
      *> §1985:X.5.3.4 GR10 - G85F02FC is cancelled with its file open:
      *> the implicit CLOSE leaves both records readable by the caller
      *> (MAIN AAAA, MAIN BBBB), the next OPEN OUTPUT in G85F02FC finds
      *> the file closed (O 00, not 41), and its USE procedure never
      *> runs (no USE line). A lost record, 41 or USE fails a leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0208.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFL ASSIGN TO "G85F0208.DAT"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  INFL.
       01  RR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS  PIC XX.
       01  OP  PIC X.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE "O" TO OP. CALL "G85F02FC" USING OP.
           MOVE "W" TO OP. CALL "G85F02FC" USING OP.
           CANCEL "G85F02FC".
           DISPLAY "CANCELLED".
           OPEN INPUT INFL.
           DISPLAY "MAIN OPEN " FS.
           READ INFL AT END MOVE "EOF " TO RR.
           DISPLAY "MAIN " RR.
           READ INFL AT END MOVE "EOF " TO RR.
           DISPLAY "MAIN " RR.
           READ INFL AT END MOVE "EOF " TO RR.
           DISPLAY "MAIN " RR.
           CLOSE INFL.
           MOVE "O" TO OP. CALL "G85F02FC" USING OP.
           MOVE "C" TO OP. CALL "G85F02FC" USING OP.
           EXIT PROGRAM.
       END PROGRAM G85F0208.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02FC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "G85F0208.DAT"
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WR PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       LINKAGE SECTION.
       01  MODE-OP PIC X.
       PROCEDURE DIVISION USING MODE-OP.
       DECLARATIVES.
       D-WF SECTION.
           USE AFTER STANDARD ERROR PROCEDURE ON WF.
       D-WF-1.
           DISPLAY "USE " WS-FS.
       END DECLARATIVES.
       S-MAIN SECTION.
       P-FC.
           IF MODE-OP = "O"
               OPEN OUTPUT WF
               DISPLAY "O " WS-FS
               MOVE "AAAA" TO WR
               WRITE WR.
           IF MODE-OP = "W"
               MOVE "BBBB" TO WR
               WRITE WR
               DISPLAY "W " WS-FS.
           IF MODE-OP = "C"
               CLOSE WF
               DISPLAY "C " WS-FS.
           EXIT PROGRAM.
       END PROGRAM G85F02FC.
      *>--- test
      *> id: pb5847_cancel_implicit_close_status_85
      *> rules: [1985-GR-X.5.3.4-10, 1985-GR-X.5.3.4-4, 1985-GR-VII.4.2.4-4]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB5847. During a CANCEL "an implicit CLOSE statement
      *> without any optional phrases is executed for each file in the
      *> open mode" (1985 X.5.3.4 GR10), and a CLOSE "causes the value of
      *> the I-O status associated with file-name-1 to be updated" (VII
      *> 4.2.4 GR4), so a FILE STATUS item that outlives the cancelled
      *> program (GST, a GLOBAL item of this container) reads 00 after the
      *> CANCEL where the subprogram's last READ left 10 (B 00; it read
      *> 10 before the fix). The reCALL's OPEN gives 00, not 41: the file
      *> was closed (the second C 00). A file NOT in the open mode gets
      *> no implicit CLOSE, so the 42 of a second explicit CLOSE stands
      *> (E 42). The
      *> contained program of a cancelled program is cancelled too (GR4),
      *> its file closed with its status stored (G 00).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5847M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GST PIC XX GLOBAL.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "W5847S".
           DISPLAY "A " GST.
           CANCEL "W5847S".
           DISPLAY "B " GST.
           CALL "W5847S".
           CANCEL "W5847S".
           CALL "W5847N".
           DISPLAY "D " GST.
           CANCEL "W5847N".
           DISPLAY "E " GST.
           CALL "W5847C".
           DISPLAY "F " GST.
           CANCEL "W5847C".
           DISPLAY "G " GST.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5847S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "W5847A.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WR PIC X(4).
       PROCEDURE DIVISION.
       P-SUB.
           OPEN OUTPUT WF.
           DISPLAY "C " GST.
           MOVE "AAAA" TO WR. WRITE WR. CLOSE WF.
           OPEN INPUT WF.
           READ WF AT END DISPLAY "UNEXPECTED EOF".
           READ WF AT END CONTINUE.
           EXIT PROGRAM.
       END PROGRAM W5847S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5847N.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT NF ASSIGN TO "W5847B.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  NF.
       01  NR PIC X(4).
       PROCEDURE DIVISION.
       P-NOPEN.
           OPEN OUTPUT NF. CLOSE NF. CLOSE NF.
           EXIT PROGRAM.
       END PROGRAM W5847N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5847C.
       PROCEDURE DIVISION.
       P-CONT.
           CALL "W5847I".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5847I.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT IF1 ASSIGN TO "W5847C.DAT"
               FILE STATUS IS GST.
       DATA DIVISION.
       FILE SECTION.
       FD  IF1.
       01  IR PIC X(4).
       PROCEDURE DIVISION.
       P-INNER.
           OPEN OUTPUT IF1. MOVE "CCCC" TO IR. WRITE IR. CLOSE IF1.
           OPEN INPUT IF1.
           READ IF1 AT END DISPLAY "UNEXPECTED EOF".
           READ IF1 AT END CONTINUE.
           EXIT PROGRAM.
       END PROGRAM W5847I.
       END PROGRAM W5847C.
       END PROGRAM W5847M.
      *>--- test
      *> id: g85_bf06_03
      *> rules: [1985-GR-X.5.3.4-2, 1985-GR-X.5.3.4-6]
      *> accept: [85]
      *>---
      * §1985:X.5.3.4 GR2 - "If the program referenced by a successfully
      * executed explicit or implicit CANCEL statement in a run unit is
      * subsequently called in that run unit, that program is in its
      * initial state."
      * §1985:X.5.3.4 GR6 - "A logical relationship to a cancelled
      * program is established only by execution of a subsequent CALL
      * statement naming that program."
      * Control: §1985:X.5.2.4 GR5 - on other entries the state "remains
      * unchanged from its state when last exited"; §1985:X.2.4.1 GR1 -
      * in the initial state a VALUE item has its defined value.
      * BF06S3 adds 1 to SCNT (VALUE 0) and DISPLAYs "S" SCNT; BF06T3 is
      * a sibling that DISPLAYs "T".
      * Expected, derived:
      * S1, S2 - first call initial, second call last-used (GR5).
      * T      - CANCEL "BF06S3" (literal form), then a CALL of another
      *          program: by GR6 that CALL does not re-establish BF06S3.
      * S1     - GR2: BF06S3 is in its initial state (0+1), not 3.
      * S2     - GR6: the CALL naming BF06S3 re-established it, so this
      *          entry is last-used again (GR5).
      * S1     - CANCEL W-PGM (identifier form, content "BF06S3") then
      *          CALL: initial state again by GR2.
      * A leg fails if a cancelled program keeps its last-used data, or
      * if a re-called program does not keep state across later calls.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0603.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-PGM PIC X(6) VALUE "BF06S3".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "BF06S3".
           CALL "BF06S3".
           CANCEL "BF06S3".
           CALL "BF06T3".
           CALL "BF06S3".
           CALL "BF06S3".
           CANCEL W-PGM.
           CALL "BF06S3".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF06S3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SCNT PIC 9 VALUE 0.
       01  SCNT-E PIC X.
       PROCEDURE DIVISION.
       S-PARA.
           ADD 1 TO SCNT.
           MOVE SCNT TO SCNT-E
           DISPLAY "S" SCNT-E.
           EXIT PROGRAM.
       END PROGRAM BF06S3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF06T3.
       PROCEDURE DIVISION.
       T-PARA.
           DISPLAY "T".
           EXIT PROGRAM.
       END PROGRAM BF06T3.
       END PROGRAM G85BF0603.
      *>--- test
      *> id: g85_bf32_04
      *> rules: [1985-GR-X.5.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:X.5.3.4 GR3 - a program named in a CANCEL statement in
      *> another program must be callable by that program. BF32C04 is
      *> COMMON and directly contained in G85BF3204, so by
      *> §1985:X.1.3.8.1 SR2 both the container and its other contained
      *> program BF32B04 may name it: each CANCELs it, and by
      *> §1985:X.5.3.4 GR2 the next CALL finds it in its initial state
      *> (CNT VALUE 0). Lines 1-3 come from BF32B04 (call, call,
      *> cancel, call: 1 2 1); lines 4-5 from the container (call: 2,
      *> cancel, call: 1). A line fails if the CANCEL is refused, is
      *> not applied to the program the name locates, or resets it
      *> when it should not.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3204.
       PROCEDURE DIVISION.
       P1.
           CALL "BF32B04".
           CALL "BF32C04".
           CANCEL "BF32C04".
           CALL "BF32C04".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF32B04.
       PROCEDURE DIVISION.
       B1.
           CALL "BF32C04".
           CALL "BF32C04".
           CANCEL "BF32C04".
           CALL "BF32C04".
           EXIT PROGRAM.
       END PROGRAM BF32B04.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF32C04 IS COMMON PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       C1.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "C CNT=" CNT-E.
           EXIT PROGRAM.
       END PROGRAM BF32C04.
       END PROGRAM G85BF3204.
      *>--- test
      *> id: g85_f02_10
      *> rules: [1985-GR-X.5.3.4-4]
      *> accept: [85]
      *>---
      *> §1985:X.5.3.4 GR4 - CANCEL "G85F02SL" also cancels its
      *> contained G85F02KL, as if a CANCEL named KL, so the implicit
      *> CLOSE of §1985:X.5.3.4 GR10 runs for KL's open file WF at the
      *> CANCEL, before any further CALL: main reads the record KL
      *> wrote (MAIN KKKK, MAIN EOF), and the next OPEN OUTPUT in KL
      *> finds the file closed (A 00, not 41).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0210.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFL ASSIGN TO "G85F0210.DAT"
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  INFL.
       01  RR PIC X(4).
       WORKING-STORAGE SECTION.
       01  FS  PIC XX.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "G85F02SL".
           CANCEL "G85F02SL".
           OPEN INPUT INFL.
           DISPLAY "MAIN OPEN " FS.
           READ INFL AT END MOVE "EOF " TO RR.
           DISPLAY "MAIN " RR.
           READ INFL AT END MOVE "EOF " TO RR.
           DISPLAY "MAIN " RR.
           CLOSE INFL.
           CALL "G85F02SL".
           EXIT PROGRAM.
       END PROGRAM G85F0210.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02SL.
       PROCEDURE DIVISION.
       P-SL.
           CALL "G85F02KL".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02KL.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "G85F0210.DAT"
               FILE STATUS IS WS-FS.
       DATA DIVISION.
       FILE SECTION.
       FD  WF.
       01  WR PIC X(4).
       WORKING-STORAGE SECTION.
       01  WS-FS PIC XX.
       PROCEDURE DIVISION.
       P-KL.
           OPEN OUTPUT WF.
           DISPLAY "A " WS-FS.
           MOVE "KKKK" TO WR.
           WRITE WR.
           EXIT PROGRAM.
       END PROGRAM G85F02KL.
       END PROGRAM G85F02SL.
      *>--- test
      *> id: 1985-GR-X_5_3_4-5
      *> rules: [1985-GR-X.5.3.4-5]
      *> accept: [85]
      *>---
      *> §1985:X.5.3.4 GR5 (THE CANCEL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "SUBA".
           CALL "SUBA".
           CALL "SUBB".
           CALL "SUBA".
           EXIT PROGRAM.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       P-A.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "A CNT=" CNT-E.
           CALL "SUBC".
       P-A-EXIT.
           EXIT PROGRAM.
       END PROGRAM SUBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBB.
       PROCEDURE DIVISION.
       P-B.
           CANCEL "SUBA".
           DISPLAY "B CANCELLED A".
       P-B-EXIT.
           EXIT PROGRAM.
       END PROGRAM SUBB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       P-C.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY "C CNT=" CNT-E.
       P-C-EXIT.
           EXIT PROGRAM.
       END PROGRAM SUBC.
      *>--- test
      *> id: 1985-GR-X_5_3_4-7
      *> rules: [1985-GR-X.5.3.4-7]
      *> accept: [85]
      *>---
      *> §1985:X.5.3.4 GR7 (THE CANCEL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPRG".
           CALL "SUBPRG".
           CANCEL "SUBPRG".
           CALL "SUBPRG".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CNT PIC 9 VALUE 0.
       01  CNT-E PIC X.
       PROCEDURE DIVISION.
       SUB-PARA.
           ADD 1 TO CNT.
           MOVE CNT TO CNT-E
           DISPLAY CNT-E.
           EXIT PROGRAM.
       END PROGRAM SUBPRG.
       END PROGRAM MAINPRG.
      *>--- test
      *> id: g85_f02_07
      *> rules: [1985-GR-X.5.3.4-8]
      *> accept: [85]
      *>---
      *> After CANCEL "G85F02SK" it and its contained G85F02KA and
      *> G85F02KB restart (K1 A1 B1; §1985:X.5.2.4 GR5, context only:
      *> g85_f02_10 witnesses X.5.3.4 GR4). §1985:X.5.3.4 GR8 -
      *> CANCEL of the never-called G85F02NV and a second CANCEL of
      *> the cancelled G85F02SK take no
      *> action; control reaches the next statement (AFTER lines); the
      *> later first call of G85F02NV finds its VALUE (NV 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0207.
       PROCEDURE DIVISION.
       P-MAIN.
           CANCEL "G85F02NV".
           DISPLAY "AFTER CANCEL NV".
           CALL "G85F02SK".
           CALL "G85F02SK".
           CANCEL "G85F02SK".
           DISPLAY "AFTER CANCEL SK".
           CANCEL "G85F02SK".
           DISPLAY "AFTER CANCEL SK AGAIN".
           CALL "G85F02SK".
           CALL "G85F02NV".
           EXIT PROGRAM.
       END PROGRAM G85F0207.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02SK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-SK.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "K" N-E.
           CALL "G85F02KA".
           CALL "G85F02KB".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02KA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-KA.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "A" N-E.
           EXIT PROGRAM.
       END PROGRAM G85F02KA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02KB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-KB.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "B" N-E.
           EXIT PROGRAM.
       END PROGRAM G85F02KB.
       END PROGRAM G85F02SK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02NV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-NV.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "NV " N-E.
           EXIT PROGRAM.
       END PROGRAM G85F02NV.
      *>--- test
      *> id: pb5241_cancel_main_program_85
      *> rules: [1985-GR-X.5.3.4-8, 1985-GR-X.5.3.4-5]
      *> accept: [85]
      *> main: yes
      *>---
      *> 1985 X.5.3.4 GR5 forbids a CANCEL that refers "directly or
      *> indirectly to any program that has been called and has not
      *> yet executed an EXIT PROGRAM statement"; the main program of
      *> the run unit is active but was never called, so GR8 governs:
      *> "No action is taken when an explicit or implicit CANCEL
      *> statement is executed naming a program that has not been
      *> called in this run unit" (kb/Work PB5241). From 2002 the same
      *> CANCEL raises EC-PROGRAM-CANCEL-ACTIVE (2023 14.9.5.4 GR5).
      *> The second line fails if the CANCEL ended the run unit (it
      *> would be missing, with the third); the third shows a count of
      *> 2 because no action means the contained PB5241S is not
      *> canceled either (GR4's cascade is part of the action), so it
      *> fails if the CANCEL cascaded (a count of 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5241M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 M PIC 9 VALUE 0.
       77 MX PIC X.
       PROCEDURE DIVISION.
       P0.
           ADD 1 TO M.
           CALL "PB5241S".
           CANCEL "PB5241M".
           MOVE M TO MX.
           DISPLAY "AFTER-SELF-CANCEL M=" MX.
           CALL "PB5241S".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5241S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 C PIC 9 VALUE 0.
       77 CX PIC X.
       PROCEDURE DIVISION.
       S0.
           ADD 1 TO C.
           MOVE C TO CX.
           DISPLAY "SUB " CX.
           EXIT PROGRAM.
       END PROGRAM PB5241S.
       END PROGRAM PB5241M.
      *>--- test
      *> id: g85_bf31_09
      *> rules: [1985-GR-X.5.3.4-9]
      *> accept: [85]
      *>---
      *> §1985:X.5.3.4 GR9 - "The contents of data items in external
      *> data records described by a program are not changed when that
      *> program is cancelled." S describes external BF31-SHR and
      *> counts its calls in BF31-CTR (VALUE 0). Call 1: S sees ALPHA,
      *> CTR=1, stores OMEGA. After the CANCEL the external record
      *> still holds OMEGA (GR9) and the recalled S sees OMEGA, while
      *> its own working-storage is back in its initial state, CTR=1
      *> again (§1985:X.5.3.4 GR2: "that program is in its initial
      *> state"). The counter half shows the CANCEL took effect, so an
      *> unchanged record is not a no-op CANCEL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3109.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BF31-SHR EXTERNAL.
           05  BF31-M-TEXT PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ALPHA" TO BF31-M-TEXT.
           CALL "G85BF3109S".
           DISPLAY "AFTER CALL   " BF31-M-TEXT.
           CANCEL "G85BF3109S".
           DISPLAY "AFTER CANCEL " BF31-M-TEXT.
           CALL "G85BF3109S".
           DISPLAY "AFTER RECALL " BF31-M-TEXT.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF3109S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  BF31-SHR EXTERNAL.
           05  BF31-S-TEXT PIC X(5).
       01  BF31-CTR PIC 9 VALUE 0.
       01  BF31-CTR-E PIC X.
       PROCEDURE DIVISION.
       S-PARA.
           ADD 1 TO BF31-CTR.
           MOVE BF31-CTR TO BF31-CTR-E
           DISPLAY "SUB SEES " BF31-S-TEXT " CTR=" BF31-CTR-E.
           MOVE "OMEGA" TO BF31-S-TEXT.
           EXIT PROGRAM.
       END PROGRAM G85BF3109S.
       END PROGRAM G85BF3109.
      *>--- test
      *> id: 1985-SR-X_5_3_3-1
      *> rules: [1985-SR-X.5.3.3-1]
      *> portable: unverified
      *>---
      *> §1985:X.5.3.3 SR1 (THE CANCEL STATEMENT). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1627 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPGM".
           CANCEL 12.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       PROCEDURE DIVISION.
       SUB-PARA.
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
       END PROGRAM MAINPGM.
