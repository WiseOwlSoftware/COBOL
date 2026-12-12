      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XVI_3_2_4-3
      *> rules: [1985-GR-XVI.3.2.4-3]
      *> accept: [85]
      *>---
      *> §1985:XVI.3.2.4 GR3 (SEGMENT-NUMBERS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the confirmation pass (the redraft of a
      *> WEAK or WRONG record, whose filed defect was fixed; re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGTST.
       PROCEDURE DIVISION.
       MAIN-CTL SECTION.
       P0.
           PERFORM IND-SEC.
           PERFORM IND-SEC.
           DISPLAY "FIXED".
           EXIT PROGRAM.
       IND-SEC SECTION 50.
       P1.
           GO TO P2.
       P2.
           DISPLAY "INITIAL".
           ALTER P1 TO PROCEED TO P3.
           GO TO P4.
       P3.
           DISPLAY "LAST-USED".
       P4.
           EXIT.
       END PROGRAM SEGTST.
      *>--- test
      *> id: 1985-SR-XVI_3_2_3-1
      *> rules: [1985-SR-XVI.3.2.3-1]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.2.3 SR1 (SEGMENT-NUMBERS). A refusal: the rule
      *> forbids line 4 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6819 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SEGTST.
000300 PROCEDURE DIVISION.
000400 MAIN-SECT SECTION 100.
000500 P1.
000600     DISPLAY "OK".
000700     STOP RUN.
