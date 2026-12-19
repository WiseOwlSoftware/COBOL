      *>--- conformance-case
      *> id: 2002-GR-8_2-p11
      *> rules: [2002-GR-8.2-p11]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> §2002:8.2 p11 (Language fundamentals). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 8.2 p11: If the locale is not found during an
      *> operation requiring a locale, the EC-LOCALE-MISSING exception
      *> condition is set to exist and the operation is unsuccessful;
      *> what the text leaves to the implementor, which this test does
      *> not show: The LOCALE clause literal is an external locale
      *> identification; 8.2 p2: format and implementation of locales
      *> may differ. Which names an environment finds is left to
      *> implementor and environment; ZZ_NOSUCH_LOCALE may exist; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> No LOCALE clause: its allowable literal content is the
      *> implementor's (§2002:12.2.6.3 GR5). A user default locale
      *> always exists (§2002:8.2 p6), so SET LOCALE ... USER-DEFAULT
      *> finds its locale and EC-LOCALE-MISSING is not raised.
       >>TURN EC-LOCALE-MISSING CHECKING ON
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. LOCMISS.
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
001700     SET LOCALE LC_ALL TO USER-DEFAULT
001800     DISPLAY "DONE"
001900     STOP RUN.
