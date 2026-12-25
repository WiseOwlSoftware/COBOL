      *>--- conformance-case
      *> id: GR-13_18_40_5-11
      *> rules: [GR-13.18.40.5-11]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.5 GR11 (PICTURE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.11.4 GR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> A locale may have no decimal separator, so the program makes
      *> the current locale one that has one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCPIC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LM IS SUITE-OTHER-LC-MONETARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ED  PIC 9(5).99 LOCALE SIZE IS 20.
       01 WS-SRC PIC 9(5)V99 VALUE 1234.56.
       01 WS-DST PIC 9(5)V99 VALUE 0.
       01 WS-OUT PIC 9(5).99.
       PROCEDURE DIVISION.
           SET LOCALE LC_MONETARY TO LM
           MOVE WS-SRC TO WS-ED
           MOVE WS-ED TO WS-DST
           IF WS-DST = 1234.56
               DISPLAY "ROUNDTRIP OK"
           ELSE
               DISPLAY "ROUNDTRIP BAD"
           END-IF
           MOVE WS-DST TO WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
