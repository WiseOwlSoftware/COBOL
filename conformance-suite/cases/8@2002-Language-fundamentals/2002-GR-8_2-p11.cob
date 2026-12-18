      *>--- conformance-case
      *> id: 2002-GR-8_2-p11
      *> rules: [2002-GR-8.2-p11]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 p11 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-MISSING CHECKING ON
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LOCMISS.
000300 ENVIRONMENT DIVISION.
000400 CONFIGURATION SECTION.
000500 SPECIAL-NAMES.
000600     LOCALE NOLOC IS "ZZ_NOSUCH_LOCALE".
000700 PROCEDURE DIVISION.
000800 DECLARATIVES.
000900 LOC-ERR SECTION.
001000     USE AFTER EXCEPTION CONDITION EC-LOCALE-MISSING.
001100 LOC-ERR-P.
001200     DISPLAY "LOCALE MISSING"
001300     STOP RUN.
001400 END DECLARATIVES.
001500 MAIN-S SECTION.
001600 MAIN-P.
001700     SET LOCALE LC_ALL TO NOLOC
001800     DISPLAY "NOT RAISED"
001900     STOP RUN.
