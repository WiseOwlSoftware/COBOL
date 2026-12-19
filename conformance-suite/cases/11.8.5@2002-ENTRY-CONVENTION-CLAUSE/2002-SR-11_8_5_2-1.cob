      *>--- conformance-case
      *> id: 2002-SR-11_8_5_2-1
      *> rules: [2002-SR-11.8.5.2-1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:11.8.5.2 SR1 (ENTRY-CONVENTION clause). An output test:
      *> the program must translate and run at 2002 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the review pass of the suite-2002 stage
      *> 1 (kb/Work PB7257), its verdict on the earlier test
      *> IMPLEMENTOR: 11.8.5.2 SR1 permits the clause in a program
      *> definition not contained within another program; GR2: the
      *> meaning of entry-convention-name-1 is implementor-defined; what
      *> the text leaves to the implementor, which this test does not
      *> show: GR2: 'The meaning of the entry convention specified by
      *> entry-convention-name-1 is implementor-defined.' 2002 defines
      *> no entry-convention-name, so COBOL may be rejected. DISPLAY
      *> WS-N shows an unedited numeric item (WiseOwl COBOL's
      *> determination: docs/CONFORMANCE.md row 2002-DOC-B.1-44); by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC X VALUE "1".
       PROCEDURE DIVISION.
           DISPLAY "OUTER " WS-N
           CALL "ECINNER"
           DISPLAY "BACK"
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECINNER.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           EXIT PROGRAM.
       END PROGRAM ECINNER.
       END PROGRAM ECOUTER.
