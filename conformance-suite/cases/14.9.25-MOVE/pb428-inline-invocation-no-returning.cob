      *>--- conformance-case
      *> id: pb428-inline-invocation-no-returning
      *> rules: [SR-14.8.3.1-p1, 2014-SR-14.8.2-p1,
      *>    2002-SR-14.7.2-p1, SR-14.9.25.3-3]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The object reference names its class, so the method that the statement binds to is known when the program is compiled."}
      *> control: strong14-returning-invoke-legal
      *> source-format: fixed
      *>---
      *> §2023:14.8.3.1: "A returning item shall be specified in the
      *> activating statement if and only if a returning item is
      *> specified in the procedure division header of the activated
      *> element. A returning item is implicitly specified in the
      *> activating element when a function or inline method invocation
      *> is referenced." (The 2014 and 2002 texts are the same.) The
      *> inline invocation implicitly specifies a returning item and
      *> the header of the method has none. Fails if the marked line is
      *> accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RIM.
       PROCEDURE DIVISION.
           DISPLAY "RETURNING INVOKE"
           GOBACK.
       END PROGRAM S14RIM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14RIC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14RCL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE S14RCL.
       01 R PIC 9(3).
       PROCEDURE DIVISION.
       P1.
           INVOKE S14RCL "NEW" RETURNING O.
           INVOKE O "R" RETURNING R.
           INVOKE O "N".
<<         MOVE O :: "N" TO R.
       END PROGRAM S14RIC.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14RCL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RV PIC 9(3).
       PROCEDURE DIVISION RETURNING RV.
           MOVE 1 TO RV.
       END METHOD R.
       IDENTIFICATION DIVISION.
       METHOD-ID. N.
       PROCEDURE DIVISION.
           CONTINUE.
       END METHOD N.
       END OBJECT.
       END CLASS S14RCL.
