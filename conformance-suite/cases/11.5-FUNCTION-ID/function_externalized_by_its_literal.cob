      *>--- conformance-case
      *> id: function_externalized_by_its_literal
      *> rules: [GR-11.5.4-1, 2014-GR-11.5.3-1, 2002-GR-11.4.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> 2023 11.5.4 GR1 (2014 11.5.3 GR1, 2002 11.4.3 GR1):
      *> "literal-1, if specified, is the name of the function that
      *> is externalized to the operating environment". The
      *> REPOSITORY entry FUNCTION TWICE AS "DBLEXT" names the
      *> function by that name: it is DOUBLE-IT, whose literal is
      *> "DBLEXT", and 21 gives 42. The function declared with the
      *> word TWICE is externalized as "OTHERFN", and it triples: a
      *> compiler that ignored the literals of the definitions would
      *> give 63 or find no function.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. TWICE AS "OTHERFN".
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN PIC 9(4).
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG-IN RETURNING RES.
       P0.
           COMPUTE RES = ARG-IN * 3
           GOBACK.
       END FUNCTION TWICE.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. DOUBLE-IT AS "DBLEXT".
       DATA DIVISION.
       LINKAGE SECTION.
       01 ARG-IN PIC 9(4).
       01 RES PIC 9(4).
       PROCEDURE DIVISION USING ARG-IN RETURNING RES.
       P0.
           COMPUTE RES = ARG-IN * 2
           GOBACK.
       END FUNCTION DOUBLE-IT.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FNBYLIT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION TWICE AS "DBLEXT".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-NUM PIC 9(4) VALUE 21.
       01 W-RES PIC ZZZ9.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION TWICE (W-NUM) TO W-RES
           DISPLAY W-RES
           STOP RUN.
       END PROGRAM FNBYLIT.
