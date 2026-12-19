      *>--- conformance-case
      *> id: 2002-GR-7_2_8_2-3
      *> rules: [2002-GR-7.2.8.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:7.2.8.2 GR3 (CALL-CONVENTION directive). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: GR3: the directive 'may also be used by the
      *> implementor to determine other details'; only acceptance of
      *> >>CALL-CONVENTION COBOL and a normal CALL are portable; what
      *> the text leaves to the implementor, which this test does not
      *> show: 'may also be used by the implementor to determine other
      *> details needed to interact with a function, method, or program'
      *> leaves which details, and their effect, to the implementor.
      *> Also, DISPLAY N shows an unedited numeric item (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.1-49); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>CALL-CONVENTION COBOL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9(3) VALUE 5.
       01 X PIC X(3) VALUE SPACES.
       PROCEDURE DIVISION.
           CALL "SUBP" USING N
           MOVE N TO X
           DISPLAY X
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 M PIC 9(3).
       PROCEDURE DIVISION USING M.
           DISPLAY "IN SUBP"
           ADD 10 TO M
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
