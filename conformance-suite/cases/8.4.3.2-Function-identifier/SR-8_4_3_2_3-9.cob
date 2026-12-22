      *>--- conformance-case
      *> id: SR-8_4_3_2_3-9
      *> rules: [SR-8.4.3.2.3-9, 2014-SR-8.4.2.2.2-9]
      *> accept: {from: 2014}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.2.3 SR9 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. OPTF.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC 9.
       01 R PIC X(4).
       PROCEDURE DIVISION USING OPTIONAL A RETURNING R.
           IF A IS OMITTED
               MOVE "OMIT" TO R
           ELSE
               MOVE "GIVN" TO R
           END-IF
           GOBACK.
       END FUNCTION OPTF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION OPTF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9 VALUE 5.
       PROCEDURE DIVISION.
           DISPLAY FUNCTION OPTF(OMITTED)
           DISPLAY FUNCTION OPTF(X)
           STOP RUN.
       END PROGRAM MAINP.
