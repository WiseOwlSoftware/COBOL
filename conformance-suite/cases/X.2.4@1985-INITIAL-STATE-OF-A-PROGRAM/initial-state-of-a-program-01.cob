      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-X_2_4_1-1
      *> rules: [1985-GR-X.2.4.1-1]
      *> accept: [85]
      *>---
      *> §1985:X.2.4.1 GR1 (INITIAL STATE OF A PROGRAM). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85IS1.
       PROCEDURE DIVISION.
       MAIN-1.
           DISPLAY "CALL 1".
           CALL "R85IS1S".
           DISPLAY "CALL 2".
           CALL "R85IS1S".
           CANCEL "R85IS1S".
           DISPLAY "CALL 3 AFTER CANCEL".
           CALL "R85IS1S".
           DISPLAY "INITIAL 1".
           CALL "R85IS1I".
           DISPLAY "INITIAL 2".
           CALL "R85IS1I".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85IS1S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77  WS-A PIC X(4) VALUE "INIT".
       01  WS-N PIC 9(3) VALUE 123.
       01  WS-G.
           05  WS-G1 PIC XX VALUE "G1".
           05  WS-G2 PIC 99 VALUE 45.
       01  WS-N-E PIC ZZ9.
       01  WS-G2-E PIC Z9.
       01  CD-COUNT-E PIC ZZZ9.
       01  CD-LEN-E PIC ZZZ9.
       COMMUNICATION SECTION.
       CD  CD-OUT FOR OUTPUT.
       01  CD-REC.
           05  CD-COUNT PIC 9(4) VALUE 1.
           05  CD-LEN PIC 9(4) VALUE 12.
           05  CD-STAT PIC XX VALUE "ZZ".
           05  CD-ERR PIC X VALUE "E".
           05  CD-DEST PIC X(12) VALUE "DEST-INIT".
       PROCEDURE DIVISION.
       SUB-1.
           MOVE WS-N TO WS-N-E
           MOVE WS-G2 TO WS-G2-E
           DISPLAY "S WS " WS-A " " WS-N-E " " WS-G1 " " WS-G2-E.
           MOVE CD-COUNT TO CD-COUNT-E
           MOVE CD-LEN TO CD-LEN-E
           DISPLAY "S CD " CD-COUNT-E " " CD-LEN-E " " CD-STAT " "
               CD-ERR
               " " CD-DEST ".".
           MOVE "USED" TO WS-A.
           MOVE 999 TO WS-N.
           MOVE "XX" TO WS-G1.
           MOVE 0 TO WS-G2.
           MOVE 7 TO CD-COUNT.
           MOVE 80 TO CD-LEN.
           MOVE "QQ" TO CD-STAT.
           MOVE "U" TO CD-ERR.
           MOVE "DEST-USED" TO CD-DEST.
       SUB-EXIT.
           EXIT PROGRAM.
       END PROGRAM R85IS1S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85IS1I IS INITIAL PROGRAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WI-A PIC X(4) VALUE "INIT".
       01  WI-N PIC 9(3) VALUE 123.
       01  WI-N-E PIC ZZ9.
       01  CD-COUNT-E PIC ZZZ9.
       01  CD-LEN-E PIC ZZZ9.
       COMMUNICATION SECTION.
       CD  CD-OUT FOR OUTPUT.
       01  CD-REC.
           05  CD-COUNT PIC 9(4) VALUE 1.
           05  CD-LEN PIC 9(4) VALUE 12.
           05  CD-STAT PIC XX VALUE "ZZ".
           05  CD-ERR PIC X VALUE "E".
           05  CD-DEST PIC X(12) VALUE "DEST-INIT".
       PROCEDURE DIVISION.
       INI-1.
           MOVE WI-N TO WI-N-E
           DISPLAY "I WS " WI-A " " WI-N-E.
           MOVE CD-COUNT TO CD-COUNT-E
           MOVE CD-LEN TO CD-LEN-E
           DISPLAY "I CD " CD-COUNT-E " " CD-LEN-E " " CD-STAT " "
               CD-ERR
               " " CD-DEST ".".
           MOVE "USED" TO WI-A.
           MOVE 999 TO WI-N.
           MOVE 7 TO CD-COUNT.
           MOVE 80 TO CD-LEN.
           MOVE "QQ" TO CD-STAT.
           MOVE "U" TO CD-ERR.
           MOVE "DEST-USED" TO CD-DEST.
       INI-EXIT.
           EXIT PROGRAM.
       END PROGRAM R85IS1I.
       END PROGRAM R85IS1.
      *>--- test
      *> id: g85_bf06_02
      *> rules: [1985-GR-X.2.4.1-2, 1985-GR-X.2.4.2-2]
      *> accept: [85]
      *>---
      * §1985:X.2.4.1 GR2 - initial state: "Files with internal file
      * connectors associated with the program are not in the open
      * mode."
      * §1985:X.2.4.2 GR2 - a program is in the initial state "The first
      * time the program is called after the execution of a CANCEL
      * statement referencing the program or a CANCEL statement
      * referencing a program that directly or indirectly contains the
      * program." Both branches are exercised: BF06C2 is CANCELled by
      * name; BF06F2 is directly contained in BF06C2.
      * Controls: §1985:X.5.2.4 GR5 (other entries: state "remains
      * unchanged from its state when last exited") and GR7 (files keep
      * their open mode on those entries). §1985:X.2.4.1 GR1 sets VALUE
      * items to their defined value in the initial state.
      * I-O status values, §1985:VII.1.3.5: 00 "successfully executed";
      * 41 "An OPEN statement is attempted for a file in the open mode";
      * 48 WRITE "on a file not open in the output" mode.
      * MAIN calls BF06C2 four times, CANCELling it after the second
      * call. Each BF06C2 entry adds 1 to CCNT (VALUE 0), shows it and
      * calls BF06F2, which adds 1 to FCNT (VALUE 0); at FCNT 1 it
      * OPENs OUTPUT its file, otherwise it WRITEs a record.
      * Expected, derived:
      * C1 / F1 OPEN 00 - first call in the run unit (X.2.4.2 GR1): the
      *   file is not open, so OPEN succeeds with 00.
      * C2 / F2 WRITE 00 - last-used state: the file is still open
      *   (X.5.2.4 GR7), so WRITE gives 00 (not 48).
      * C1 / F1 OPEN 00 - after CANCEL "BF06C2", BF06C2 is initial
      *   (first branch: CCNT back to 0+1); BF06F2 is initial (second
      *   branch: its container was cancelled), so FCNT is 1 and its
      *   file is not in the open mode: OPEN gives 00, where a
      *   connector left open would give 41.
      * C2 / F2 WRITE 00 - the next call is again a last-used entry.
      * A leg fails if either counter survives the CANCEL or the file
      * connector is still open after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF0602.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "BF06C2".
           CALL "BF06C2".
           CANCEL "BF06C2".
           CALL "BF06C2".
           CALL "BF06C2".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF06C2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CCNT PIC 9 VALUE 0.
       01  CCNT-E PIC X.
       PROCEDURE DIVISION.
       C-PARA.
           ADD 1 TO CCNT.
           MOVE CCNT TO CCNT-E
           DISPLAY "C" CCNT-E.
           CALL "BF06F2".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BF06F2.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FF ASSIGN TO "BF0602.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FST.
       DATA DIVISION.
       FILE SECTION.
       FD  FF.
       01  FREC PIC X(4).
       WORKING-STORAGE SECTION.
       01  FCNT PIC 9 VALUE 0.
       01  FST PIC XX VALUE SPACES.
       01  FCNT-E PIC X.
       PROCEDURE DIVISION.
       F-PARA.
           ADD 1 TO FCNT.
           IF FCNT = 1
               OPEN OUTPUT FF
               MOVE FCNT TO FCNT-E
               DISPLAY "F" FCNT-E " OPEN " FST
           ELSE
               MOVE "REC1" TO FREC
               WRITE FREC
               MOVE FCNT TO FCNT-E
               DISPLAY "F" FCNT-E " WRITE " FST.
           EXIT PROGRAM.
       END PROGRAM BF06F2.
       END PROGRAM BF06C2.
       END PROGRAM G85BF0602.
      *>--- test
      *> id: 1985-GR-X_2_4_1-3
      *> rules: [1985-GR-X.2.4.1-3]
      *> accept: [85]
      *>---
      *> §1985:X.2.4.1 GR3 (INITIAL STATE OF A PROGRAM). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-MODE PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       M-PARA.
           MOVE 1 TO W-MODE.
           CALL "SUBPGM" USING W-MODE.
           CANCEL "SUBPGM".
           MOVE 2 TO W-MODE.
           CALL "SUBPGM" USING W-MODE.
           DISPLAY "DONE".
           EXIT PROGRAM.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  LK-MODE PIC 9.
       PROCEDURE DIVISION USING LK-MODE.
       S-MAIN.
           IF LK-MODE = 1
               PERFORM P1 THRU P2
               DISPLAY "RETURNED"
               GO TO P-END.
           GO TO P1.
       P1.
           DISPLAY "IN P1".
           IF LK-MODE = 1
               GO TO P-END.
       P2.
           DISPLAY "IN P2".
       P3.
           DISPLAY "IN P3".
       P-END.
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
      *>--- test
      *> id: 1985-GR-X_2_4_1-4
      *> rules: [1985-GR-X.2.4.1-4]
      *> accept: [85]
      *>---
      *> §1985:X.2.4.1 GR4 (INITIAL STATE OF A PROGRAM). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       PROCEDURE DIVISION.
       M-START.
           CALL "SUBPROG".
           CALL "SUBPROG".
           DISPLAY "DONE".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG IS INITIAL PROGRAM.
       PROCEDURE DIVISION.
       S-SWITCH.
           GO TO S-FIRST.
       S-FIRST.
           DISPLAY "FIRST".
           ALTER S-SWITCH TO PROCEED TO S-SECOND.
           GO TO S-EXIT.
       S-SECOND.
           DISPLAY "SECOND".
       S-EXIT.
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
