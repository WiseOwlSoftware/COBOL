      *>--- conformance-case
      *> id: 2002-FMT-7_2_8_1
      *> rules: [2002-FMT-7.2.8.1,
      *>    2014-FMT-7.3.8.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:7.2.8.1 (CALL-CONVENTION directive). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       >>CALL-CONVENTION COBOL
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "START".
       PROCEDURE DIVISION.
           DISPLAY W
           CALL "SUBP" USING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X(5).
       PROCEDURE DIVISION USING L.
           MOVE "CALLD" TO L
           EXIT PROGRAM.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
