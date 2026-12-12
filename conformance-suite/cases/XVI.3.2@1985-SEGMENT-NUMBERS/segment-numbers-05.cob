      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-SR-XVI_3_2_3-2
      *> rules: [1985-SR-XVI.3.2.3-2]
      *> accept: [85]
      *>---
      *> §1985:XVI.3.2.3 SR2 (SEGMENT-NUMBERS). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGTST.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION 10.
       M-1.
           PERFORM SUB-SEC.
           ALTER S-1 TO PROCEED TO S-3.
           PERFORM SUB-SEC.
           EXIT PROGRAM.
       SUB-SEC SECTION.
       S-1.
           GO TO S-2.
       S-2.
           DISPLAY "FIRST".
           GO TO S-4.
       S-3.
           DISPLAY "ALTERED".
       S-4.
           EXIT.
       END PROGRAM SEGTST.
      *>--- test
      *> id: 1985-SR-XVI_3_2_3-3
      *> rules: [1985-SR-XVI.3.2.3-3]
      *> portable: unverified
      *>---
      *> §1985:XVI.3.2.3 SR3 (SEGMENT-NUMBERS). A refusal: the rule
      *> forbids line 5 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL6819 there; a compiler that accepts it fails.
      *> Placed from written and run by the 1985 audit's drafts pass (a
      *> draft that mismatched on an older build, re-run to MATCH with
      *> its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SEGTST.
000300 PROCEDURE DIVISION.
000400 DECLARATIVES.
000500 ERR-SEC SECTION 50.
000600     USE AFTER STANDARD ERROR PROCEDURE ON INPUT.
000700 ERR-PARA.
000800     EXIT.
000900 END DECLARATIVES.
001000 MAIN-SEC SECTION.
001100 MAIN-PARA.
001200     DISPLAY "OK".
001300     STOP RUN.
