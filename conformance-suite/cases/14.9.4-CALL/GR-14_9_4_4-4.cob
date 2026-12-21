      *>--- conformance-case
      *> id: GR-14_9_4_4-4
      *> rules: [GR-14.9.4.4-4]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.4.4 GR4 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ARG PIC 9(3) VALUE 21.
       01 WS-RES PIC 9(3) VALUE 0.
       PROCEDURE DIVISION.
           CALL "DOUBLER" USING BY REFERENCE WS-ARG
               RETURNING WS-RES
           END-CALL
           DISPLAY WS-RES
           DISPLAY WS-ARG
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOUBLER.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-ARG PIC 9(3).
       01 LK-RES PIC 9(3).
       PROCEDURE DIVISION USING LK-ARG RETURNING LK-RES.
           COMPUTE LK-RES = LK-ARG * 2
           GOBACK.
       END PROGRAM DOUBLER.
