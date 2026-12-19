      *>--- conformance-case
      *> id: SR-11_9_7_3-1
      *> rules: [SR-11.9.7.3-1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:11.9.7.3 SR1 (ENTRY-CONVENTION clause). An output test:
      *> the program must translate and run at 2023 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENTCONV.
       OPTIONS.
           ENTRY-CONVENTION IS COBOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 0.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           ADD 1 TO WS-N
           CALL "INNER"
           MOVE WS-N TO WS-N-E
           DISPLAY "OUTER " WS-N-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNER.
       PROCEDURE DIVISION.
           DISPLAY "INNER"
           GOBACK.
       END PROGRAM INNER.
       END PROGRAM ENTCONV.
