      *>--- conformance-case
      *> id: 2002-GR-14_5_6-8
      *> rules: [2002-GR-14.5.6-8]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.6 GR8 (Execution). An output test: the program must
      *> translate and run at 2002 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the review pass of the suite-2002 stage 1 (kb/Work
      *> PB7257), its verdict on the earlier test IMPLEMENTOR: if a
      *> locale is not specified as an argument, category LC_TIME from
      *> the current locale is used; what the text leaves to the
      *> implementor, which this test does not show: The locales a
      *> processor provides and the names that identify them are left to
      *> the implementor, so a literal "C" in the LOCALE clause need not
      *> name any locale. If it does not, SET LOCALE and LOCALE-DATE(...
      *> LOC-C) fail, and what the program shows is open; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LCTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(80) VALUE SPACES.
       01 WS-B PIC X(80) VALUE SPACES.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET LOCALE LC_ALL TO USER-DEFAULT
           MOVE FUNCTION LOCALE-DATE("20240315") TO WS-A
           MOVE FUNCTION LOCALE-DATE("20240315") TO WS-B
           IF WS-A = WS-B
               DISPLAY "DATE SAME"
           ELSE
               DISPLAY "DATE DIFF"
           END-IF
           MOVE FUNCTION LOCALE-TIME("143000") TO WS-A
           MOVE FUNCTION LOCALE-TIME("143000") TO WS-B
           IF WS-A = WS-B
               DISPLAY "TIME SAME"
           ELSE
               DISPLAY "TIME DIFF"
           END-IF
           STOP RUN.
