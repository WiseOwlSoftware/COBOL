      *>--- conformance-case
      *> id: FMT-15_53_2
      *> rules: [FMT-15.53.2, DOC-A.4.9-4, RV-15.53.1-p2,
      *>    RV-15.6-T21.47]
      *> accept: {from: 2023}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> §2023:15.53.2 (LOCALE-TIME function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The time of day is also formatted with the locale-name of each
      *> of two locales, whose formats the harness promises to differ. A
      *> compiler that ignores argument-2 shows THE LOCALES AGREE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LTIME.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE L1 IS SUITE-LOCALE
           LOCALE L2 IS SUITE-OTHER-LC-TIME.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T PIC X(80).
       01 WS-1 PIC X(80).
       01 WS-2 PIC X(80).
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-TIME ("134500") TO WS-T
           IF WS-T NOT = SPACES
              DISPLAY "FORMATTED"
           ELSE
              DISPLAY "BLANK"
           END-IF
           MOVE FUNCTION LOCALE-TIME ("134500" L1) TO WS-1
           MOVE FUNCTION LOCALE-TIME ("134500" L2) TO WS-2
           IF WS-1 NOT = WS-2
              DISPLAY "THE LOCALES DIFFER"
           ELSE
              DISPLAY "THE LOCALES AGREE"
           END-IF
           STOP RUN.
