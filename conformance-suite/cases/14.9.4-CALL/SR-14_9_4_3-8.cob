      *>--- conformance-case
      *> id: SR-14_9_4_3-8
      *> rules: [SR-14.9.4.3-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.4.3 SR8 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPROG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BITS PIC 1(8) USAGE BIT VALUE B"10100000".
       PROCEDURE DIVISION.
           CALL "SUBPROG" USING BY REFERENCE BITS
           IF BITS = B"01010101"
               DISPLAY "CHANGED"
           ELSE
               DISPLAY "UNCHANGED"
           END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBPROG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-BITS PIC 1(8) USAGE BIT.
       PROCEDURE DIVISION USING L-BITS.
           IF L-BITS = B"10100000"
               DISPLAY "MATCH"
           ELSE
               DISPLAY "NOMATCH"
           END-IF
           MOVE B"01010101" TO L-BITS
           GOBACK.
       END PROGRAM SUBPROG.
       END PROGRAM MAINPROG.
