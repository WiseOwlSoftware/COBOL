      *>--- conformance-case
      *> id: 2002-GR-8_2_1-p1
      *> rules: [2002-GR-8.2.1-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2.1 p1 (Locales). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: 8.2.1 p1
      *> only names locale fields (d_fmt date representation, t_fmt time
      *> representation) 'defined in ISO/IEC 9945-2'; their values come
      *> from the locale, not COBOL; what the text leaves to the
      *> implementor, which this test does not show: 'These and other
      *> relevant locale fields are defined in ISO/IEC 9945-2': the 2002
      *> text fixes no locale or d_fmt/t_fmt content. Whether
      *> LOCALE-DATE/TIME return non-space text depends on the runtime
      *> locale; the expected OK lines assume it; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCTST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC X(80) VALUE SPACES.
       01 WS-TIME PIC X(80) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE FUNCTION LOCALE-DATE ("20020115") TO WS-DATE
           DISPLAY "LOCALE-DATE CALLED"
           MOVE FUNCTION LOCALE-TIME ("123000") TO WS-TIME
           DISPLAY "LOCALE-TIME CALLED"
           STOP RUN.
