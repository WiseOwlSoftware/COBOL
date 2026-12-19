      *>--- conformance-case
      *> id: FMT-15_25_2
      *> rules: [FMT-15.25.2]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:15.25.2 (DAY-TO-YYYYDDD function). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:15.25.4 RV1) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DTYDDD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-DDD PIC 999.
       01 WS-RES PIC 9(7).
       01  WS-DDD-E PIC ZZ9.
       01  WS-RES-E PIC ZZZZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION MOD (FUNCTION DAY-TO-YYYYDDD (95005) 1000)
             TO WS-DDD
           MOVE WS-DDD TO WS-DDD-E
           DISPLAY WS-DDD-E
           MOVE FUNCTION MOD (FUNCTION DAY-TO-YYYYDDD (95123 50) 1000)
             TO WS-DDD
           MOVE WS-DDD TO WS-DDD-E
           DISPLAY WS-DDD-E
           MOVE FUNCTION DAY-TO-YYYYDDD (95005 50 2000) TO WS-RES
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           STOP RUN.
