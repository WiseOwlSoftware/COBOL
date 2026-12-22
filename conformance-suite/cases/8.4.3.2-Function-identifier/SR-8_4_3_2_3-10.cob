      *>--- conformance-case
      *> id: SR-8_4_3_2_3-10
      *> rules: [SR-8.4.3.2.3-10, 2014-SR-8.4.2.2.2-10]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.2.3 SR10 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (checked against the 2023 text, §2023:8.4.3.2.3 SR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLEIT.
       DATA DIVISION.
       LINKAGE SECTION.
       01 N PIC S9(4) COMP.
       01 R PIC S9(4) COMP.
       PROCEDURE DIVISION USING BY VALUE N RETURNING R.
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
       01 A PIC S9(4) COMP VALUE 21.
       01 D PIC 9(4).
       01  D-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION DOUBLEIT(A) TO D
           MOVE D TO D-E
           DISPLAY D-E
           MOVE A TO D
           MOVE D TO D-E
           DISPLAY D-E
           MOVE FUNCTION DOUBLEIT(7) TO D
           MOVE D TO D-E
           DISPLAY D-E
           STOP RUN.
       END PROGRAM MAINP.
