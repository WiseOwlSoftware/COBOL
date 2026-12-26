      *>--- conformance-case
      *> id: SR-10_6_2-1
      *> rules: [SR-10.6.2-1, GR-8.3.2.2.10-p1, GR-10.2-p1, GR-10.2-p2,
      *>    GR-10.3-p1, 2014-SR-14.2.2-10, FMT-11.5.2, SR-14.2.2-10, 2014-GR-11.5.3-2, GR-11.5.4-2,
      *>    2014-GR-8.3.1.1.1.10-p1, 2014-GR-10.2-p2, GR-11.5.4-1,
      *>    2014-GR-11.5.3-1, 2002-GR-11.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:10.6.2 SR1 (COBOL compilation group). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLE-IT IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-IN  PIC 9(4).
       01 LK-OUT PIC 9(4).
       PROCEDURE DIVISION USING LK-IN RETURNING LK-OUT.
       END FUNCTION DOUBLE-IT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLE-IT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) VALUE 21.
       01 WS-R PIC 9(4) VALUE 0.
       01  WS-R-E PIC ZZZ9.
       PROCEDURE DIVISION.
           COMPUTE WS-R = FUNCTION DOUBLE-IT(WS-A)
           MOVE WS-R TO WS-R-E
           DISPLAY WS-R-E
           DISPLAY "PROTOTYPE FIRST OK"
           STOP RUN.
       END PROGRAM MAINPROG.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLE-IT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-IN  PIC 9(4).
       01 LK-OUT PIC 9(4).
       PROCEDURE DIVISION USING LK-IN RETURNING LK-OUT.
           COMPUTE LK-OUT = LK-IN * 2
           GOBACK.
       END FUNCTION DOUBLE-IT.
