      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_2
      *> rules: [2002-GR-8.2-T1.2]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:8.2 Table 1 row 2 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: LC_CTYPE | Character classification and case
      *> conversion; a locale "has effect only for compilation units
      *> using language features that reference a locale."; what the
      *> text leaves to the implementor, which this test does not show:
      *> "The implementor shall specify the manner in which the user
      *> default locale is defined". What LC_CTYPE holds is left open,
      *> so a locale's classification or case conversion cannot be shown
      *> portably. The test names no locale, so LC_CTYPE never governs
      *> it; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCCTYPE2.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_CTYPE TO USER-DEFAULT
           DISPLAY "LC_CTYPE SET"
           STOP RUN.
