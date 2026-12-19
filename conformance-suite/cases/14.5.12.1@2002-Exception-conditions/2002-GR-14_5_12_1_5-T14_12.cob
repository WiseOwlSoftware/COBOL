      *>--- conformance-case
      *> id: 2002-GR-14_5_12_1_5-T14_12
      *> rules: [2002-GR-14.5.12.1.5-T14.12]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:14.5.12.1.5 Table 14 row 12 (Exception conditions). An
      *> output test: the program must translate and run at 2002 and
      *> DISPLAY exactly the lines its .out holds, the outcome the rule
      *> requires. Placed from written and run by the review pass of the
      *> suite-2002 stage 1 (kb/Work PB7257), its verdict on the earlier
      *> test IMPLEMENTOR: Row 12: EC-DATA-CONVERSION NF 'Conversion
      *> failed because of incomplete character correspondence'. The
      *> test converts "ABC", which converts fully, so it never raises
      *> it; what the text leaves to the implementor, which this test
      *> does not show: Both coded character sets, and which national
      *> characters lack an alphanumeric counterpart, are left to the
      *> implementor. So no portable program can force an incomplete
      *> correspondence to raise EC-DATA-CONVERSION; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>TURN EC-DATA-CONVERSION CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECDC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC N(3).
       01 X PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION NATIONAL-OF("ABC") TO N
           MOVE FUNCTION DISPLAY-OF(N) TO X
           DISPLAY X
           IF FUNCTION EXCEPTION-STATUS = SPACES
              DISPLAY "NO EC"
           ELSE
              DISPLAY "EC SET"
           END-IF
           STOP RUN.
