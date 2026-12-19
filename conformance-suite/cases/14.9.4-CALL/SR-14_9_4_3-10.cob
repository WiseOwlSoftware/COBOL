      *>--- conformance-case
      *> id: SR-14_9_4_3-10
      *> rules: [SR-14.9.4.3-10]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.4.3 SR10 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(5) VALUE "AAAAA".
       01 WS-N PIC 9(3) VALUE 1.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           CALL "SUBP" USING BY REFERENCE WS-X WS-N
           DISPLAY WS-X
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LX PIC X(5).
       01 LN PIC 9(3).
       PROCEDURE DIVISION USING LX LN.
           MOVE "BBBBB" TO LX
           ADD 41 TO LN
           GOBACK.
       END PROGRAM SUBP.
       END PROGRAM MAINP.
