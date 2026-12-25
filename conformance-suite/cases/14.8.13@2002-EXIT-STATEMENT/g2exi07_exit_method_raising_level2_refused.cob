      *>--- conformance-case
      *> id: g2exi07_exit_method_raising_level2_refused
      *> rules: [2002-SR-14.8.13.2-3, 2014-SR-14.9.13.2-3]
      *> flag: {kind: syntax, at: [2002, 2014]}
      *> control: g2exi07_exit_method_raising_level2_ok
      *> source-format: fixed
      *>---
      *> §2002:14.8.13.2 SR3 (§2014:14.9.13.2 SR3), under the heading
      *> FORMATS 2, 3, AND 4: "Exception-name-1 shall be a level-3
      *> exception-name as specified in the rules for exception
      *> conditions". EC-BOUND is a level-2 name (§2002:14.5.12.1), and the
      *> statement is EXIT METHOD, format 3. The control names the level-3
      *> name EC-BOUND-SUBSCRIPT.
      *> A compiler that has the rule for EXIT PROGRAM alone accepts the
      *> marked line. Fails if it is accepted in silence.
       IDENTIFICATION DIVISION.
       CLASS-ID. G2EXI07 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION USING W.
       P1.
           IF W = "Y"
<<             EXIT METHOD RAISING EXCEPTION EC-BOUND
           END-IF
           DISPLAY "OK".
       END METHOD M1.
       END OBJECT.
       END CLASS G2EXI07.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2EXI07M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS G2EXI07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE G2EXI07.
       01 V PIC X VALUE "N".
       PROCEDURE DIVISION.
       M-P.
           INVOKE G2EXI07 "NEW" RETURNING O
           INVOKE O "M1" USING V
           GOBACK.
       END PROGRAM G2EXI07M.
