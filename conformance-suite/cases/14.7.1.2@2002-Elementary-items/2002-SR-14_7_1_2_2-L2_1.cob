      *>--- conformance-case
      *> id: 2002-SR-14_7_1_2_2-L2_1
      *> rules: [2002-SR-14.7.1.2.2-L2.1, 2014-SR-14.8.1.2.2-L2.1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:14.7.1.2.2 SRL2.1 (Elementary items). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ARG-A PIC X(5) VALUE "HELLO".
       01 ARG-N PIC 9(3) VALUE 123.
       01  ARG-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBPGM" USING ARG-A ARG-N
           DISPLAY ARG-A
           MOVE ARG-N TO ARG-N-E
           DISPLAY ARG-N-E
           STOP RUN.
       END PROGRAM MAINPGM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P-A PIC X(5).
       01 P-N PIC 9(3).
       PROCEDURE DIVISION USING P-A P-N.
           DISPLAY P-A
           MOVE "WORLD" TO P-A
           ADD 1 TO P-N
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
