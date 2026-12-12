      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-GR-XVI_2_3_4-3
      *> rules: [1985-GR-XVI.2.3.4-3]
      *> accept: [85]
      *>---
      *> §1985:XVI.2.3.4 GR3 (THE SEGMENT-LIMIT CLAUSE). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGLIM.
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       P0.
           PERFORM S49.
           PERFORM S49.
           EXIT PROGRAM.
       S49 SECTION 49.
       A1.
           GO TO A2.
       A2.
           DISPLAY "FIRST".
           ALTER A1 TO PROCEED TO A3.
           GO TO A4.
       A3.
           DISPLAY "SECOND".
       A4.
           EXIT.
       END PROGRAM SEGLIM.
      *>--- test
      *> id: 1985-SR-XVI_2_3_3-1
      *> rules: [1985-SR-XVI.2.3.3-1]
      *> portable: unverified
      *>---
      *> §1985:XVI.2.3.3 SR1 (THE SEGMENT-LIMIT CLAUSE). A refusal: the
      *> rule forbids line 7 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL6819 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SEGLIM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. XYZ.
       OBJECT-COMPUTER. XYZ
           SEGMENT-LIMIT IS 50.
       PROCEDURE DIVISION.
       MAIN-SECT SECTION.
       P1.
           DISPLAY "OK".
           STOP RUN.
