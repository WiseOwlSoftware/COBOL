      *>--- conformance-case
      *> id: SR-13_18_2_3-3
      *> rules: [SR-13.18.2.3-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.2.3 SR3 (ANY LENGTH clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-TEXT PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           CALL "INNERP" USING BY REFERENCE WS-TEXT
           DISPLAY WS-TEXT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-LEN PIC 99.
       01  WS-LEN-E PIC Z9.
       LINKAGE SECTION.
       01 LK-TEXT PIC X ANY LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE LK-TEXT.
           MOVE FUNCTION LENGTH(LK-TEXT) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           DISPLAY LK-TEXT
           MOVE "WORLD" TO LK-TEXT
           GOBACK.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
