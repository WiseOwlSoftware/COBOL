      *>--- conformance-case
      *> id: SR-8_4_3_2_3-5
      *> rules: [SR-8.4.3.2.3-5]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.2.3 SR5 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC 9(4).
       01 R PIC 9(4).
       PROCEDURE DIVISION USING N RETURNING R.
           COMPUTE R = N * 2
           GOBACK.
       END FUNCTION DOUBLEIT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION DOUBLEIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FP USAGE FUNCTION-POINTER TO DOUBLEIT.
       01 X PIC 9(4) VALUE 21.
       01 Y PIC 9(4).
       01  Y-E PIC ZZZ9.
       PROCEDURE DIVISION.
           SET FP TO ADDRESS OF FUNCTION DOUBLEIT
           COMPUTE Y = FP (X)
           MOVE Y TO Y-E
           DISPLAY Y-E
           STOP RUN.
       END PROGRAM MAINP.
