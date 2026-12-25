      *>--- conformance-case
      *> id: 2002-GR-13_16_38_4-14
      *> rules: [2002-GR-13.16.38.4-14, 2014-FMT-13.18.40.1,
      *>    GR-13.18.40.5-14, 2014-GR-13.18.40.4-14, FMT-13.18.40.2,
      *>    2002-SR-13.16.38.2-5, 2014-SR-13.18.40.2-5,
      *>    SR-13.18.40.3-5, 2002-GR-14.5.8-3, 2002-FMT-13.16.38.1,
      *>    GR-14.6.13.1.6-T13.69, 2014-GR-14.6.12.1.5-T14.53,
      *>    2002-GR-14.5.12.1.5-T14.43]
      *> accept: {from: 2002}
      *> requires: [A.3-46, A.4.9]
      *> source-format: fixed
      *>---
      *> E9 and EZ: the truncated character is a zero and "a space caused
      *> by a suppressed zero", so no exception condition is set to exist
      *> and EC SET is not displayed for them. One digit is kept, for
      *> the size of a group is the locale's. EX has the size of its
      *> edited value exactly: nothing is truncated, and no exception
      *> condition is set to exist either.
      *> §2002:13.16.38.4 GR14 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-LOCALE-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCSZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SRC PIC 9(5) VALUE 12345.
       01 ED PICTURE $9(5) LOCALE SIZE 3.
       01 EX PICTURE 9 LOCALE SIZE 1.
       01 E9 PICTURE 99 LOCALE SIZE 1.
       01 EZ PICTURE Z9 LOCALE SIZE 1.
       PROCEDURE DIVISION.
       DECLARATIVES.
       LS-ERR SECTION.
           USE AFTER EXCEPTION CONDITION EC-LOCALE-SIZE.
       LS-PARA.
           DISPLAY "EC SET".
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           MOVE 5 TO EX.
           IF EX = "5" DISPLAY "EXACT SIZE"
           ELSE DISPLAY "WRONG: EXACT SIZE".
           MOVE 5 TO E9.
           IF E9 = "5" DISPLAY "ZERO TRUNCATED"
           ELSE DISPLAY "WRONG: ZERO TRUNCATED".
           MOVE 5 TO EZ.
           IF EZ = "5" DISPLAY "SPACE TRUNCATED"
           ELSE DISPLAY "WRONG: SPACE TRUNCATED".
           MOVE SRC TO ED.
           STOP RUN.
