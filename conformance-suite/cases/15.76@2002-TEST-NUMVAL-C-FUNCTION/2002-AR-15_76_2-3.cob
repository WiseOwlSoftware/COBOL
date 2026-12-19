      *>--- conformance-case
      *> id: 2002-AR-15_76_2-3
      *> rules: [2002-AR-15.76.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:15.76.2 AR3 (TEST-NUMVAL-C function). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 15.76.2 AR3: locale-name-1 shall be associated
      *> with a locale in SPECIAL-NAMES. If the required locale is not
      *> available, EC-LOCALE-MISSING is set; what the text leaves to
      *> the implementor, which this test does not show: 'If the
      *> required locale is not available' leaves open which external
      *> locale names (here "POSIX") exist. When one is missing,
      *> EC-LOCALE-MISSING is set, but with checking off the result is
      *> unstated. Only acceptance is portable; by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TNVCLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LOC-1 IS "POSIX".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-R PIC S9(4) VALUE 99.
       01 WS-F PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF WS-F = 1
               MOVE FUNCTION TEST-NUMVAL-C ("123" LOCALE LOC-1)
                 TO WS-R
           END-IF
           DISPLAY "LOCALE FORM ACCEPTED"
           STOP RUN.
