      *>--- conformance-case
      *> id: GR-8_4_3_2_4-8
      *> rules: [GR-8.4.3.2.4-8]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.4.3.2.4 GR8 (Function-identifier). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the API drafts
      *> (corrected against the 2023 text, §2023:8.4.3.2.4 GR8) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       FUNCTION-ID. CHKARG.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P1 PIC X(5).
       01 R PIC X(7).
       PROCEDURE DIVISION USING BY REFERENCE OPTIONAL P1
           RETURNING R.
       >>TURN EC-FUNCTION-ARG-OMITTED CHECKING ON
           IF P1 IS OMITTED
               MOVE "OMITTED" TO R
           ELSE
               MOVE "PRESENT" TO R
           END-IF
           GOBACK.
       END FUNCTION CHKARG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION CHKARG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           DISPLAY FUNCTION CHKARG(OMITTED)
           DISPLAY FUNCTION CHKARG(A)
           STOP RUN.
       END PROGRAM MAINP.
