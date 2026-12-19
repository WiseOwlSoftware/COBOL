      *>--- conformance-case
      *> id: 2002-GR-C_2_1-T1_5
      *> rules: [2002-GR-C.2.1-T1.5]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:C.2.1 Table 1 row 5 (?). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: C.2.1:
      *> characters 'recommended for use in programming language
      *> identifiers' — Hebrew 05D0-05EA is a recommendation, not a
      *> requirement on every compiler; what the text leaves to the
      *> implementor, which this test does not show: Annex C only
      *> 'presents the characters ... recommended for use'. Whether a
      *> compiler accepts extended letters such as Hebrew in
      *> user-defined words, and how it encodes source text, is the
      *> implementor's choice. X-א may be refused; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. HEBTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X-ALEF PIC X(4) VALUE "ALEF".
       01 X-BET PIC X(3) VALUE "BET".
       01 X-SHALOM PIC X(6) VALUE "SHALOM".
       PROCEDURE DIVISION.
           DISPLAY X-ALEF
           DISPLAY X-BET
           DISPLAY X-SHALOM
           STOP RUN.
