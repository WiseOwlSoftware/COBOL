      *>--- conformance-case
      *> id: 2002-GR-8_2-T1_6
      *> rules: [2002-GR-8.2-T1.6]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.2 Table 1 row 6 (Language fundamentals). An output
      *> test: the program must translate and run at 2002 and DISPLAY
      *> exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: LC_TIME | Date and time formats; LOCALE-DATE
      *> formats by the current runtime locale, set at activation to the
      *> user default locale (8.2 p5); what the text leaves to the
      *> implementor, which this test does not show: 8.2 p6: 'The
      *> implementor shall specify the manner in which the user default
      *> locale is defined'. Which LC_TIME format, and whether it is
      *> complete or valid (EC-LOCALE-INVALID per p11), is left to the
      *> implementor. The text and blankness of the result are not
      *> portable; by scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTIME1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DATE PIC X(40) VALUE SPACES.
       PROCEDURE DIVISION.
           MOVE FUNCTION LOCALE-DATE("20240315") TO WS-DATE
           DISPLAY "LOCALE-DATE ACCEPTED"
           DISPLAY "END"
           STOP RUN.
