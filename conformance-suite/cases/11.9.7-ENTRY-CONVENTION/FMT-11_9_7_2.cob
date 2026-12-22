      *>--- conformance-case
      *> id: FMT-11_9_7_2
      *> rules: [FMT-11.9.7.2, 2014-FMT-11.9.6.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:11.9.7.2 (ENTRY-CONVENTION clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:11.9.7.3 SR1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ECMAIN.
       OPTIONS.
           ENTRY-CONVENTION COBOL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(3) VALUE 5.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           ADD 10 TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           DISPLAY "DONE"
           STOP RUN.
       END PROGRAM ECMAIN.
