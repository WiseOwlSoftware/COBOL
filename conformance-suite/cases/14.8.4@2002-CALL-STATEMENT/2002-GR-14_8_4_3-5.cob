      *>--- conformance-case
      *> id: 2002-GR-14_8_4_3-5
      *> rules: [2002-GR-14.8.4.3-5, 2014-GR-14.9.4.3-5, GR-14.9.4.4-5,
      *>    GR-8.6.7-3, 2014-GR-8.6.6-3, 2002-GR-8.6.6-3,
      *>    2002-FMT-14.8.4.1, 2014-FMT-14.9.4.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:14.8.4.3 GR5 (CALL statement). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "A".
       01 B PIC X VALUE "B".
       01 C PIC X VALUE "C".
       01 D PIC X VALUE "D".
       PROCEDURE DIVISION.
           CALL "SUBPGM" USING C BY CONTENT A B BY REFERENCE D
           DISPLAY C A B D
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPGM.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X.
       01 P2 PIC X.
       01 P3 PIC X.
       01 P4 PIC X.
       PROCEDURE DIVISION USING P1 P2 P3 P4.
           MOVE "X" TO P1 P2 P3 P4
           EXIT PROGRAM.
       END PROGRAM SUBPGM.
       END PROGRAM MAINPGM.
