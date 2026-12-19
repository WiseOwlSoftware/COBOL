      *>--- conformance-case
      *> id: SR-14_9_4_3-22
      *> rules: [SR-14.9.4.3-22]
      *> accept: {from: 2023}
      *> requires: [A.3-16]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.4.3 SR22 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: BY VALUE is an argument of Format 2
      *> (program-prototype) only (§2023:14.9.4.2); the directly
      *> contained program is called AS NESTED (§2023:14.9.4.3 SR15).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NUM BINARY-LONG VALUE 5.
       01 WS-SHOW PIC 999.
       01  WS-SHOW-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" AS NESTED USING BY VALUE WS-NUM
           MOVE WS-NUM TO WS-SHOW
           MOVE WS-SHOW TO WS-SHOW-E
           DISPLAY WS-SHOW-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT PIC 999.
       01  WS-OUT-E PIC ZZ9.
       LINKAGE SECTION.
       01 LS-NUM BINARY-LONG.
       PROCEDURE DIVISION USING BY VALUE LS-NUM.
           ADD 10 TO LS-NUM
           MOVE LS-NUM TO WS-OUT
           MOVE WS-OUT TO WS-OUT-E
           DISPLAY WS-OUT-E
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
