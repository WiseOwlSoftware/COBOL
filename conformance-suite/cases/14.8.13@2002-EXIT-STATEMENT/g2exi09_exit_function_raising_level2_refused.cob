      *>--- conformance-case
      *> id: g2exi09_exit_function_raising_level2_refused
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2exi09_exit_function_raising_level2_ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.13.2 SR3 (§2014:14.9.13.2 SR3), under the heading
      *> FORMATS 2, 3, AND 4: "Exception-name-1 shall be a level-3
      *> exception-name as specified in the rules for exception
      *> conditions". EC-BOUND is a level-2 name (§2002:14.5.12.1), and the
      *> statement is EXIT FUNCTION, format 4. The control names the level-3
      *> name EC-BOUND-SUBSCRIPT.
      *> A compiler that has the rule for EXIT PROGRAM alone accepts the
      *> marked line. Fails if it is accepted in silence.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2EXI09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
       P1.
           MOVE "OK" TO R
           IF W = "Y"
<<             EXIT FUNCTION RAISING EXCEPTION EC-BOUND
           END-IF.
       END FUNCTION G2EXI09.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXI09M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2EXI09.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC X(2).
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION G2EXI09 TO E
           DISPLAY E
           GOBACK.
       END PROGRAM G2EXI09M.
