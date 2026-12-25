      *>--- conformance-case
      *> id: g2exi10_exit_function_raising_unlisted_user_refused
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2exi10_exit_function_raising_unlisted_user_ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.13.2 SR3 (§2014:14.9.13.2 SR3), under the heading
      *> FORMATS 2, 3, AND 4: "If exception-name-1 is a level-3
      *> exception-name for EC-USER, exception-name-1 shall be specified in
      *> the RAISING phrase of the procedure division header of the source
      *> element in which this EXIT statement is contained." The header has
      *> no RAISING phrase, and the statement is EXIT FUNCTION, format 4.
      *> The control's header has the name.
      *> A compiler that has the rule for EXIT PROGRAM alone accepts the
      *> marked line. Fails if it is accepted in silence.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. G2EXI10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "N".
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
       P1.
           MOVE "OK" TO R
           IF W = "Y"
<<             EXIT FUNCTION RAISING EXCEPTION EC-USER-N10
           END-IF.
       END FUNCTION G2EXI10.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXI10M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION G2EXI10.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC X(2).
       PROCEDURE DIVISION.
       M-P.
           MOVE FUNCTION G2EXI10 TO E
           DISPLAY E
           GOBACK.
       END PROGRAM G2EXI10M.
