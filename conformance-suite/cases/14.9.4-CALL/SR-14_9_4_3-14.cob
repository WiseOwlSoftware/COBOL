      *>--- conformance-case
      *> id: SR-14_9_4_3-14
      *> rules: [SR-14.9.4.3-14, 2014-SR-14.9.4.2-14,
      *>    2014-SR-8.3.1.1.1-p13]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR14 (CALL statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:14.9.4.3 SR14) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> The rule binds only a restricted program-pointer: PU is not
      *> restricted, so it has no signature that could differ, and the
      *> second CALL is legal too. Fails if a pointer without a
      *> program-prototype of its own is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP-P AS "SUBP" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       PROCEDURE DIVISION USING LK-N.
       END PROGRAM SUBP-P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM SUBP-P AS "SUBP".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PP-T TYPEDEF USAGE PROGRAM-POINTER TO SUBP-P.
       01 PP TYPE PP-T.
       01 PU USAGE PROGRAM-POINTER.
       01 W-N PIC 9(4) VALUE 10.
       01  W-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           SET PP TO ADDRESS OF PROGRAM SUBP-P
           CALL PP AS SUBP-P USING W-N
           MOVE W-N TO W-N-E
           DISPLAY "AFTER " W-N-E
           SET PU TO ADDRESS OF PROGRAM SUBP-P
           CALL PU AS SUBP-P USING W-N
           MOVE W-N TO W-N-E
           DISPLAY "AFTER " W-N-E
           STOP RUN.
       END PROGRAM MAINP.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBP AS "SUBP".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  LK-N-E PIC ZZZ9.
       LINKAGE SECTION.
       01 LK-N PIC 9(4).
       PROCEDURE DIVISION USING LK-N.
           ADD 5 TO LK-N
           MOVE LK-N TO LK-N-E
           DISPLAY "IN SUBP " LK-N-E
           GOBACK.
       END PROGRAM SUBP.
