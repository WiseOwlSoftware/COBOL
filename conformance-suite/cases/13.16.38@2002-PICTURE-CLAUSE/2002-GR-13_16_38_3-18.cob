      *>--- conformance-case
      *> id: 2002-GR-13_16_38_3-18
      *> rules: [2002-GR-13.16.38.3-18, 2014-GR-13.18.40.3-18]
      *> accept: [2002, 2014]
      *> requires: [2014-A.4.8, 2014-A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:13.16.38.3 GR18 (PICTURE clause). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR18: the PICTURE clause takes effect in VALIDATE
      *> format validation, "in accordance with the character
      *> classification and monetary specification in the locale"; it
      *> governs Format 2 only; what the text leaves to the implementor,
      *> which this test does not show: For Format 2 the check follows
      *> the locale, the current locale when locale-name-1 is omitted.
      *> The 2002 text leaves its separators, grouping, sign and
      *> currency open, so only a character no locale counts a digit is
      *> portable (WiseOwl COBOL's determination: docs/CONFORMANCE.md
      *> row 2002-DOC-B.1-66); by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-REC.
          05 WS-NUM    PIC 999 LOCALE SIZE 3.
       01 WS-STATUS.
          05 WS-ST1    PIC X VALUE SPACE
             VALIDATE-STATUS IS "E" WHEN ERROR
             ON FORMAT FOR WS-NUM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "12A" TO WS-REC
           VALIDATE WS-REC
           DISPLAY "NUM:" WS-ST1
           STOP RUN.
