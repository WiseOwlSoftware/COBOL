      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XVI_1_4_3-3
      *> rules: [1985-GR-XVI.1.4.3-3]
      *> accept: [85]
      *>---
      *> §1985:XVI.1.4.3 GR3 (ORGANIZATION). An output test: the program
      *> must translate and run at 85 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 1985 audit's drafts pass (a draft that
      *> mismatched on an older build, re-run to MATCH with its
      *> expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SEGTST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  CNT PIC 9 VALUE 0.
000700 PROCEDURE DIVISION.
000800 MAIN-SEC SECTION.
000900 MAIN-PARA.
001000     MOVE 0 TO CNT.
001100     GO TO SW.
001200 BACK-PARA.
001300     ADD 1 TO CNT.
001400     IF CNT < 2 GO TO SW.
001500     EXIT PROGRAM.
001600 IND-SEC SECTION 60.
001700 SW.
001800     GO TO NORMAL-P.
001900 NORMAL-P.
002000     DISPLAY "INITIAL".
002100     ALTER SW TO PROCEED TO ALTERED-P.
002200     GO TO BACK-PARA.
002300 ALTERED-P.
002400     DISPLAY "ALTERED".
002500     GO TO BACK-PARA.
       END PROGRAM SEGTST.
      *>--- test
      *> id: 1985-GR-XVI_1_4_3-L2_1
      *> rules: [1985-GR-XVI.1.4.3-L2.1]
      *> accept: [85]
      *>---
      *> §1985:XVI.1.4.3 GRL2.1 (ORGANIZATION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the triage of the drafts that did not
      *> match (a suspect draft corrected) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SEGLAST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 PROCEDURE DIVISION.
000600 MAIN-SEC SECTION 0.
000700 M1.
000800     GO TO I0.
000900 F1.
001000     DISPLAY "FIXED".
001100 F2.
001200     EXIT PROGRAM.
001300 IND-SEC SECTION 50.
001400 I0.
001500     GO TO I1.
001600 I1.
001700     DISPLAY "INITIAL".
001800     ALTER I0 TO PROCEED TO I2.
001900     PERFORM F1.
002000     GO TO I0.
002100 I2.
002200     DISPLAY "ALTERED".
002300     EXIT PROGRAM.
       END PROGRAM SEGLAST.
      *>--- test
      *> id: 1985-GR-XVI_1_4_3-L2_2
      *> rules: [1985-GR-XVI.1.4.3-L2.2]
      *> accept: [85]
      *>---
      *> §1985:XVI.1.4.3 GRL2.2 (ORGANIZATION). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       S50 SECTION 50.
       P1.
           ALTER P2 TO PROCEED TO P4.
           CALL "SUBPROG".
           GO TO P2.
       P2.
           GO TO P3.
       P3.
           DISPLAY "INITIAL".
           EXIT PROGRAM.
       P4.
           DISPLAY "LAST-USED".
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       PROCEDURE DIVISION.
       S1.
           EXIT PROGRAM.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
      *>--- test
      *> id: 1985-SR-XVI_1_4_1-p1
      *> rules: [1985-SR-XVI.1.4.1-p1]
      *> portable: unverified
      *>---
      *> §1985:XVI.1.4.1 p1 (ORGANIZATION). A refusal: the rule forbids
      *> line 10 of the program below, and WiseOwl refuses it at 85 with
      *> COBOL2121 there; a compiler that accepts it fails. Placed from
      *> written and run by the PB5453 reader of
      *> lineage-reads-1985/s-19.json by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      * s-19 p08: an unqualified P is ambiguous although the two
      * P paragraphs are in different segments (1985 XVI.1.4.1 p1).
      * p1: segmentation does not affect qualification).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S19P08B.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       M-1.
           PERFORM P OF A-SEC.
           PERFORM P.
           STOP RUN.
       A-SEC SECTION 10.
       P.
           DISPLAY "A-P".
       B-SEC SECTION 60.
       P.
           DISPLAY "B-P".
      *>--- test
      *> id: pb5924-seg-all-sections-85
      *> rules: [1985-SR-XVI.1.4.1-p1]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:XVI.1.4.1 (cite.py: OK): "when segmentation is used, the entire Procedure Division must be in sections"
      *> A section with a segment-number and a paragraph outside every section: refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGNS.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "P0".
       S1 SECTION 50.
       P1.
           DISPLAY "P1".
           STOP RUN.
      *>--- test
      *> id: pb5924-seg-classification-85
      *> rules: [1985-SR-XVI.1.4.1-p1, 1985-GR-XVI.1.4.3-p1]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:XVI.1.4.1 (cite.py: OK): "each section must be classified as belonging either to the fixed portion or to one of the independent segments"
      *> An unnumbered section is fixed (its ALTER persists across PERFORMs); a section 50 is
      *> independent (each explicit entry from segment 0 returns its GO TO to its initial state).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGCLS.
       PROCEDURE DIVISION.
       MAIN SECTION.
       M1.
           PERFORM FIX.
           PERFORM FIX.
           PERFORM IND.
           PERFORM IND.
           EXIT PROGRAM.
       FIX SECTION.
       F2.
           GO TO F3.
       F3.
           DISPLAY "F3".
           ALTER F2 TO PROCEED TO F4.
       F4.
           DISPLAY "F4".
       IND SECTION 50.
       I2.
           GO TO I3.
       I3.
           DISPLAY "I3".
           ALTER I2 TO PROCEED TO I4.
       I4.
           DISPLAY "I4".
       END PROGRAM SEGCLS.
