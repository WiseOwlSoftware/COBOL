      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_5_2_4-15
      *> rules: [1985-GR-X.5.2.4-15]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR15 (THE CALL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPG.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "MAIN START".
           CALL "SUBA".
           DISPLAY "MAIN END".
           EXIT PROGRAM.
       END PROGRAM MAINPG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBA.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SUBA START".
           CALL "SUBB".
           DISPLAY "SUBA END".
       P2.
           EXIT PROGRAM.
       END PROGRAM SUBA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBB.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SUBB".
       P2.
           EXIT PROGRAM.
       END PROGRAM SUBB.
      *>--- test
      *> id: 1985-GR-X_5_2_4-16
      *> rules: [1985-GR-X.5.2.4-16]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR16 (THE CALL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-FLAG PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       P-MAIN.
           IF WS-FLAG = 1
               CALL "SUBPGM"
                   ON OVERFLOW DISPLAY "OVERFLOW"
               END-CALL
               DISPLAY "AFTER CALL"
           END-IF.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       PROCEDURE DIVISION.
       P-SUB.
           DISPLAY "IN SUB".
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
      *>--- test
      *> id: 1985-GR-X_5_2_4-2
      *> rules: [1985-GR-X.5.2.4-2]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR2 (THE CALL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPRG.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "BEFORE CALL".
           CALL "SUBPRG".
           DISPLAY "AFTER CALL 1".
           CALL "SUBPRG"
               ON OVERFLOW DISPLAY "OVERFLOW"
           END-CALL.
           DISPLAY "AFTER CALL 2".
           CALL "SUBPRG"
               ON EXCEPTION DISPLAY "EXCEPTION"
           END-CALL.
           DISPLAY "AFTER CALL 3".
           CALL "SUBPRG"
               ON EXCEPTION DISPLAY "EXCEPTION"
               NOT ON EXCEPTION DISPLAY "NOT EXCEPTION 1"
                                DISPLAY "NOT EXCEPTION 2"
           END-CALL.
           DISPLAY "AFTER CALL 4".
           EXIT PROGRAM.
       END PROGRAM MAINPRG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPRG.
       PROCEDURE DIVISION.
       S1.
           DISPLAY "IN SUBPRG".
           EXIT PROGRAM.
       END PROGRAM SUBPRG.
      *>--- test
      *> id: 1985-GR-X_5_2_4-3
      *> rules: [1985-GR-X.5.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR3 (THE CALL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CALLER.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "NOSUCHPG"
               ON EXCEPTION
                   DISPLAY "EXCEPTION"
               NOT ON EXCEPTION
                   DISPLAY "CALLED"
           END-CALL.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM CALLER.
      *>--- test
      *> id: g85_f02_04
      *> rules: [1985-GR-X.5.2.4-4]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR4 - two programs named G85F02DP and two named
      *> G85F02CM. Mechanism a: G85F0204 calls its directly contained
      *> G85F02DP and G85F02CM (NESTED DP, COMMON CM FROM MAIN).
      *> Mechanism b: contained G85F02P2 calls the common G85F02CM of
      *> its container (COMMON CM FROM P2). Mechanism c: G85F02P2 calls
      *> G85F02DP, which is neither directly contained in P2 nor common,
      *> so the separately compiled one runs (SEPARATE DP), and that one
      *> calls G85F02CM, which only the separate CM answers. A wrong
      *> pick or a refusal of the duplicate names fails a leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0204.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WHO PIC X(4) VALUE "MAIN".
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "G85F02DP".
           CALL "G85F02CM" USING WHO.
           CALL "G85F02P2".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02DP.
       PROCEDURE DIVISION.
       P-DP.
           DISPLAY "NESTED DP".
           EXIT PROGRAM.
       END PROGRAM G85F02DP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02CM IS COMMON PROGRAM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  CALLER PIC X(4).
       PROCEDURE DIVISION USING CALLER.
       P-CM.
           DISPLAY "COMMON CM FROM " CALLER.
           EXIT PROGRAM.
       END PROGRAM G85F02CM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02P2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WHO PIC X(4) VALUE "P2".
       PROCEDURE DIVISION.
       P-P2.
           CALL "G85F02CM" USING WHO.
           CALL "G85F02DP".
           EXIT PROGRAM.
       END PROGRAM G85F02P2.
       END PROGRAM G85F0204.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02DP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WHO PIC X(4) VALUE "SDP".
       PROCEDURE DIVISION.
       P-SDP.
           DISPLAY "SEPARATE DP".
           CALL "G85F02CM" USING WHO.
           EXIT PROGRAM.
       END PROGRAM G85F02DP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02CM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  CALLER PIC X(4).
       PROCEDURE DIVISION USING CALLER.
       P-SCM.
           DISPLAY "SEPARATE CM FROM " CALLER.
           EXIT PROGRAM.
       END PROGRAM G85F02CM.
      *>--- test
      *> id: g85_f02_03
      *> rules: [1985-GR-X.5.2.4-5, 1985-GR-X.5.2.4-6]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR5 - G85F02SB (not initial) and its contained
      *> G85F02NB keep state between calls (S2 N2) and are both initial
      *> on the first call after CANCEL "G85F02SB" (S1 N1 again).
      *> §1985:X.5.2.4 GR6 - G85F02IB is INITIAL: it and its contained
      *> G85F02NC are initial on every call (I1 M1 twice).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0203.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "G85F02SB".
           CALL "G85F02SB".
           CANCEL "G85F02SB".
           DISPLAY "CANCELLED".
           CALL "G85F02SB".
           CALL "G85F02IB".
           CALL "G85F02IB".
           EXIT PROGRAM.
       END PROGRAM G85F0203.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02SB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-SB.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "S" N-E.
           CALL "G85F02NB".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02NB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-NB.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "N" N-E.
           EXIT PROGRAM.
       END PROGRAM G85F02NB.
       END PROGRAM G85F02SB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02IB IS INITIAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-IB.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "I" N-E.
           CALL "G85F02NC".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P-NC.
           ADD 1 TO N.
           MOVE N TO N-E
           DISPLAY "M" N-E.
           EXIT PROGRAM.
       END PROGRAM G85F02NC.
       END PROGRAM G85F02IB.
      *>--- test
      *> id: 1985-GR-X_5_2_4-7
      *> rules: [1985-GR-X.5.2.4-7]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR7 (THE CALL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OP PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE 1 TO OP CALL "SUBP" USING OP
           MOVE 2 TO OP CALL "SUBP" USING OP
           MOVE 3 TO OP CALL "SUBP" USING OP
           EXIT PROGRAM.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "SUBPF".
       DATA DIVISION.
       FILE SECTION.
       FD F LABEL RECORDS ARE STANDARD.
       01 R PIC X.
       LINKAGE SECTION.
       01 OP PIC 9.
       PROCEDURE DIVISION USING OP.
       S1.
           IF OP = 1
               OPEN OUTPUT F
               MOVE "A" TO R WRITE R
               MOVE "B" TO R WRITE R
               CLOSE F
               OPEN INPUT F
           END-IF
           IF OP < 3
               READ F AT END DISPLAY "EOF" END-READ
               DISPLAY R
           END-IF
           IF OP = 3 CLOSE F END-IF.
       S2.
           EXIT PROGRAM.
       END PROGRAM SUBP.
      *>--- test
      *> id: g85_f02_05
      *> rules: [1985-GR-X.5.2.4-7]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR7 - G85F02FW leaves its file open across calls:
      *> the WRITE on the second entry finds it open (W 00) and the read
      *> back shows both records in order; after CANCEL the program is
      *> initial again, its file not open, so OPEN OUTPUT gives 00, not
      *> 41 (file already open). A wrong status or record fails a leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0205.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFL ASSIGN TO "G85F0205.DAT"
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
           MOVE "O" TO OP. CALL "G85F02FW" USING OP.
           MOVE "W" TO OP. CALL "G85F02FW" USING OP.
           MOVE "C" TO OP. CALL "G85F02FW" USING OP.
           OPEN INPUT INFL.
           READ INFL AT END MOVE "EOF " TO RR.
           DISPLAY "MAIN " RR.
           READ INFL AT END MOVE "EOF " TO RR.
           DISPLAY "MAIN " RR.
           CLOSE INFL.
           MOVE "O" TO OP. CALL "G85F02FW" USING OP.
           CANCEL "G85F02FW".
           MOVE "O" TO OP. CALL "G85F02FW" USING OP.
           MOVE "C" TO OP. CALL "G85F02FW" USING OP.
           EXIT PROGRAM.
       END PROGRAM G85F0205.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02FW.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT WF ASSIGN TO "G85F0205.DAT"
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
       P-FW.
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
       END PROGRAM G85F02FW.
      *>--- test
      *> id: 1985-GR-X_5_2_4-8
      *> rules: [1985-GR-X.5.2.4-8]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR8 (THE CALL STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO DATAFILE
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT EXT-FILE.
           MOVE "REC1" TO EXT-REC.
           WRITE EXT-REC.
           MOVE "REC2" TO EXT-REC.
           WRITE EXT-REC.
           MOVE "REC3" TO EXT-REC.
           WRITE EXT-REC.
           CLOSE EXT-FILE.
           OPEN INPUT EXT-FILE.
           READ EXT-FILE AT END DISPLAY "EOF".
           DISPLAY "MAIN " EXT-REC.
           CALL "SUBPROG".
           READ EXT-FILE AT END DISPLAY "EOF".
           DISPLAY "MAIN " EXT-REC.
           CLOSE EXT-FILE.
           EXIT PROGRAM.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT EXT-FILE ASSIGN TO DATAFILE
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  EXT-FILE IS EXTERNAL.
       01  EXT-REC PIC X(4).
       PROCEDURE DIVISION.
       SUB-PARA.
           READ EXT-FILE AT END DISPLAY "EOF".
           DISPLAY "SUB " EXT-REC.
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
      *>--- test
      *> id: g85_f02_06
      *> rules: [1985-GR-X.5.2.4-8]
      *> accept: [85]
      *>---
      *> §1985:X.5.2.4 GR8 - G85F0206 opens the EXTERNAL file and reads
      *> record 1; the called G85F02XR reads through the same external
      *> connector (record 2), its first entry and its exit leave the
      *> file open and positioned, so the caller reads record 3 and then
      *> meets end of file. A reset or lost position fails a leg.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0206.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85F0206.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XR PIC X(4).
       PROCEDURE DIVISION.
       P-MAIN.
           OPEN OUTPUT XF.
           MOVE "REC1" TO XR. WRITE XR.
           MOVE "REC2" TO XR. WRITE XR.
           MOVE "REC3" TO XR. WRITE XR.
           CLOSE XF.
           OPEN INPUT XF.
           READ XF AT END MOVE "EOF " TO XR.
           DISPLAY "MAIN " XR.
           CALL "G85F02XR".
           READ XF AT END MOVE "EOF " TO XR.
           DISPLAY "MAIN " XR.
           READ XF AT END MOVE "EOF " TO XR.
           DISPLAY "MAIN " XR.
           CLOSE XF.
           EXIT PROGRAM.
       END PROGRAM G85F0206.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F02XR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "G85F0206.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL.
       01  XR PIC X(4).
       PROCEDURE DIVISION.
       P-XR.
           READ XF AT END MOVE "EOF " TO XR.
           DISPLAY "SUB " XR.
           EXIT PROGRAM.
       END PROGRAM G85F02XR.
