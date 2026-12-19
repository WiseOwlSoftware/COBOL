      *>--- conformance-case
      *> id: 2002-SR-8_3_1_1_1-L3_1
      *> rules: [2002-SR-8.3.1.1.1-L3.1]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.3.1.1.1 SRL3.1 (COBOL words). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      * FUNCTION DEFINITION WHOSE EXTERNALIZED NAME IS DBLFN
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DBL AS "DBLFN".
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END FUNCTION DBL.
      * PROGRAM REFERRING TO IT VIA REPOSITORY AS PHRASE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWICE AS "DBLFN".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WN PIC 9(4) VALUE 21.
       01 WR PIC 9(4).
       01  WR-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION TWICE(WN) TO WR
           MOVE WR TO WR-E
           DISPLAY WR-E
           STOP RUN.
       END PROGRAM MAINP.
