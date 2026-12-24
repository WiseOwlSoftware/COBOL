      *>--- conformance-case
      *> id: 2002-GR-14_5_6-6
      *> rules: [2002-GR-14.5.6-6]
      *> accept: [2002, 2014]
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2002:14.5.6 GR6 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: If a
      *> locale-name is not specified, category LC_MONETARY in the
      *> locale current at the time of editing or de-editing is used;
      *> what the text leaves to the implementor, which this test does
      *> not show: 14.5.6 GR1: 'At run unit activation, the user default
      *> locale becomes the current locale'. That locale comes from the
      *> environment, so its currency sign, separators and fraction
      *> digits are open. Only an integer edit/de-edit round trip is
      *> fixed; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCMON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ED  PIC $9(6) LOCALE SIZE IS 30.
       01 WS-NUM PIC 9(6) VALUE ZERO.
       01 WS-OUT PIC -(5)9.
       PROCEDURE DIVISION.
           MOVE 1234 TO WS-ED
           MOVE WS-ED TO WS-NUM
           MOVE WS-NUM TO WS-OUT
           DISPLAY WS-OUT
           MOVE 7 TO WS-ED
           MOVE WS-ED TO WS-NUM
           MOVE WS-NUM TO WS-OUT
           DISPLAY WS-OUT
           STOP RUN.
