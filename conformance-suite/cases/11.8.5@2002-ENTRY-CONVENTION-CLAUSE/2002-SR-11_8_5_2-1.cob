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
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECOUTER.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 1.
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
