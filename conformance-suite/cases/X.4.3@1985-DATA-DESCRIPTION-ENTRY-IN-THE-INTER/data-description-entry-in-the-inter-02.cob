      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-X_4_3_3-1
      *> rules: [1985-SR-X.4.3.3-1]
      *> accept: [85]
      *>---
      *> §1985:X.4.3.3 SR1 (THE DATA DESCRIPTION ENTRY IN THE
      *> INTER-PROGRAM COMMUNICATION MODULE). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDIPC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-NUM IS GLOBAL PIC S9(3)
           SIGN IS LEADING SEPARATE CHARACTER VALUE -12.
       01  G-NAME IS GLOBAL PIC X(5) JUSTIFIED RIGHT.
       01  G-AMT IS GLOBAL PIC ZZ9 BLANK WHEN ZERO.
       01  G-BIN IS GLOBAL PIC 9(4) USAGE IS BINARY
           SYNCHRONIZED RIGHT VALUE 7.
       01  G-OUT IS GLOBAL PIC 9(4).
       01  G-TXT IS GLOBAL PIC X(4) VALUE "WXYZ".
       01  G-ALT REDEFINES G-TXT IS GLOBAL PIC XX.
       01  W-PARM PIC S9(3)
           SIGN IS TRAILING SEPARATE CHARACTER VALUE +45.
       01  W-PARM-E PIC 999+.
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "SUBPGM" USING W-PARM.
           MOVE W-PARM TO W-PARM-E
           DISPLAY W-PARM-E.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G-NUM-E PIC +999.
       01  G-OUT-E PIC ZZZ9.
       LINKAGE SECTION.
       01  LK-PARM PIC S9(3) SIGN IS TRAILING SEPARATE CHARACTER.
       PROCEDURE DIVISION USING LK-PARM.
       SUB-PARA.
           MOVE G-NUM TO G-NUM-E
           DISPLAY G-NUM-E.
           MOVE "AB" TO G-NAME.
           DISPLAY G-NAME.
           MOVE 0 TO G-AMT.
           DISPLAY ">" G-AMT "<".
           ADD 1 TO G-BIN.
           MOVE G-BIN TO G-OUT.
           MOVE G-OUT TO G-OUT-E
           DISPLAY G-OUT-E.
           DISPLAY G-ALT.
           SUBTRACT 50 FROM LK-PARM.
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
       END PROGRAM DDIPC.
      *>--- test
      *> id: g85_f06_06
      *> rules: [1985-SR-X.4.3.3-4, 1985-GR-X.4.3.4-1]
      *> accept: [85]
      *>---
      *> §1985:X.4.3.3 SR4 - the GLOBAL clause stands in a data
      *>   description entry whose level-number is 01 (WS-GRP); the
      *>   names subordinate to it are then global (§1985:X.4.6.4
      *>   GR1), so the contained program G85F0606I references WS-G-A,
      *>   WS-G-N and the condition-name G-TWELVE without describing
      *>   them: lines "I GRP=" and "I G-TWELVE".
      *> §1985:X.4.3.4 GR1 - the Inter-Program Communication data
      *>   description entry: the EXTERNAL clause (X-23) makes WS-EXT
      *>   one record for G85F0606 and the separately compiled
      *>   G85F0606X (§1985:X.4.5.4 GR1), the GLOBAL clause (X-24)
      *>   works as above, and every other clause (PICTURE, VALUE,
      *>   level 88) behaves as the Nucleus module states: lines
      *>   "X SEES" and "OUTER EXT=".
      *> A leg fails if either level-01 entry is refused, if the
      *> separately compiled program sees its own copy of WS-EXT, or
      *> if the global group's members are not visible inside.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0606.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-EXT IS EXTERNAL.
           05  WS-EXT-A PIC X(4).
           05  WS-EXT-N PIC 9(3).
       01  WS-GRP IS GLOBAL.
           05  WS-G-A   PIC X(4) VALUE "GRPA".
           05  WS-G-N   PIC 9(2) VALUE 12.
               88  G-TWELVE VALUE 12.
       01  WS-EXT-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE "EXTA" TO WS-EXT-A.
           MOVE 5 TO WS-EXT-N.
           CALL "G85F0606X".
           CALL "G85F0606I".
           MOVE WS-EXT-N TO WS-EXT-N-E
           DISPLAY "OUTER EXT=" WS-EXT-A " " WS-EXT-N-E.
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0606I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-G-N-E PIC Z9.
       PROCEDURE DIVISION.
       P-INNER.
           MOVE WS-G-N TO WS-G-N-E
           DISPLAY "I GRP=" WS-G-A " " WS-G-N-E.
           IF G-TWELVE
               DISPLAY "I G-TWELVE YES"
           ELSE
               DISPLAY "I G-TWELVE NO".
           EXIT PROGRAM.
       END PROGRAM G85F0606I.
       END PROGRAM G85F0606.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0606X.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-EXT IS EXTERNAL.
           05  WS-X-A   PIC X(4).
           05  WS-X-N   PIC 9(3).
       01  WS-X-N-E PIC ZZ9.
       PROCEDURE DIVISION.
       P-X.
           MOVE WS-X-N TO WS-X-N-E
           DISPLAY "X SEES " WS-X-A " " WS-X-N-E.
           MOVE "XSET" TO WS-X-A.
           ADD 1 TO WS-X-N.
           EXIT PROGRAM.
       END PROGRAM G85F0606X.
