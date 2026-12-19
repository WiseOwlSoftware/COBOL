      *>--- conformance-case
      *> id: SR-14_9_4_3-9
      *> rules: [SR-14.9.4.3-9]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.4.3 SR9 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:14.9.4.4 GR4) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-RES PIC 9(4) VALUE 7.
       01  WS-RES-E PIC ZZZ9.
       PROCEDURE DIVISION.
           CALL "INNERP" RETURNING WS-RES
           MOVE WS-RES TO WS-RES-E
           DISPLAY WS-RES-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-RET PIC 9(4).
       PROCEDURE DIVISION RETURNING LK-RET.
           MOVE 42 TO LK-RET
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
