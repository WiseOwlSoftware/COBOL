      *>--- conformance-case
      *> id: 2002-GR-8_3_1_1_1_14-p1
      *> rules: [2002-GR-8.3.1.1.1.14-p1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: whether "C" is allowable content of literal-4 of
      *> the LOCALE clause is the implementor's (§2002:12.2.6.3 GR5;
      *> §2002:B.1 item 144, an optional item), so whether the program
      *> translates is the implementor's; no LOCALE operand is
      *> portable.
      *> §2002:8.3.1.1.1.14 p1 (User-defined words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: A locale-name identifies a locale that specifies a
      *> set of cultural elements. A locale-name is defined in the
      *> SPECIAL-NAMES paragraph; what the text leaves to the
      *> implementor, which this test does not show: The locale a
      *> locale-name identifies is named by an external name or literal
      *> ("C") whose meaning, and whether it exists at run time, the
      *> implementor decides. A portable test can show only that the
      *> locale-name is accepted in SPECIAL-NAMES; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LOCPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE MY-LOCALE IS "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM PIC 9(3) VALUE 123.
       01 WS-ED  PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "LOCALE DEFINED"
           MOVE WS-NUM TO WS-ED
           DISPLAY WS-ED
           STOP RUN.
