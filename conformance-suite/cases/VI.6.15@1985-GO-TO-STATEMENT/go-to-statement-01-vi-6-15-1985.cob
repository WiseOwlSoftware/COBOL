      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_15_2
      *> rules: [1985-FMT-VI.6.15.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.15.2 (THE GO TO STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  IDX PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       P0.
           GO TO P1 P2 P3 DEPENDING ON IDX.
           DISPLAY "FELL THROUGH".
           GO TO P9.
       P1.
           DISPLAY "P1".
           GO TO P9.
       P2.
           DISPLAY "P2".
           MOVE 4 TO IDX.
           GO TO P1 P2 P3 DEPENDING ON IDX.
           DISPLAY "NO TRANSFER".
           ALTER P4 TO PROCEED TO P5.
           GO TO P4.
       P3.
           DISPLAY "P3".
       P4.
           GO TO.
       P5.
           DISPLAY "P5".
       P9.
           EXIT PROGRAM.
       END PROGRAM GOTEST.
      *>--- test
      *> id: 1985-GR-VI_6_15_4-2
      *> rules: [1985-GR-VI.6.15.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.15.4 GR2 (THE GO TO STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. ALTGO.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 PROCEDURE DIVISION.
000600 MAIN-PARA.
000700     DISPLAY "START".
000800     ALTER SWITCH-PARA TO PROCEED TO TARGET-PARA.
000900     GO TO SWITCH-PARA.
001000 SWITCH-PARA.
001100     GO TO.
001200 WRONG-PARA.
001300     DISPLAY "WRONG".
001400     EXIT PROGRAM.
001500 TARGET-PARA.
001600     DISPLAY "ALTERED".
001700     EXIT PROGRAM.
       END PROGRAM ALTGO.
      *>--- test
      *> id: 1985-GR-VI_6_15_4-3
      *> rules: [1985-GR-VI.6.15.4-3]
      *> accept: [85]
      *>---
      *> §1985:VI.6.15.4 GR3 (THE GO TO STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTODEP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       P-MAIN.
           GO TO P-ONE P-TWO DEPENDING ON WS-N.
           DISPLAY "NO TRANSFER 3".
           MOVE 0 TO WS-N.
           GO TO P-ONE P-TWO DEPENDING ON WS-N.
           DISPLAY "NO TRANSFER 0".
           MOVE 2 TO WS-N.
           GO TO P-ONE P-TWO DEPENDING ON WS-N.
           DISPLAY "WRONG".
           EXIT PROGRAM.
       P-ONE.
           DISPLAY "ONE".
           EXIT PROGRAM.
       P-TWO.
           DISPLAY "TWO".
           EXIT PROGRAM.
       END PROGRAM GOTODEP.
      *>--- test
      *> id: 1985-SR-VI_6_15_3-2
      *> rules: [1985-SR-VI.6.15.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.15.3 SR2 (THE GO TO STATEMENT). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL1757 there; a compiler that accepts it fails.
      *> Placed from written and run by the triage of the drafts that
      *> did not match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALTR.
       PROCEDURE DIVISION.
       P0.
           ALTER P1 TO PROCEED TO P3.
       P1.
           DISPLAY "A" GO TO P2.
       P2.
           DISPLAY "B".
           STOP RUN.
       P3.
           DISPLAY "C".
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_15_3-3
      *> rules: [1985-SR-VI.6.15.3-3]
      *> portable: unverified
      *>---
      *> §1985:VI.6.15.3 SR3 (THE GO TO STATEMENT). A refusal: the rule
      *> forbids line 8 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6818 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GOTEST.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "START".
       P1.
           DISPLAY "IN P1".
           GO TO.
       P2.
           DISPLAY "END".
           STOP RUN.
