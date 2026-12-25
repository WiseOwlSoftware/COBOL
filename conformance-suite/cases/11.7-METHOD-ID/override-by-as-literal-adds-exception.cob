      *>--- conformance-case
      *> id: override-by-as-literal-adds-exception
      *> rules: [SR-11.7.3-9, 2014-SR-11.7.2-9, 2002-SR-11.6.2-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: override-by-as-literal-changes-parameter-control
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR9 (§2014:11.7.2 SR9, §2002:11.6.2 SR9): "If
      *> method-name-1 or literal-1 is the same as a method-name
      *> inherited or implemented by the containing definition, the
      *> parameter declarations, returning item, and exceptions that may
      *> be raised on the procedure division header shall obey the rules
      *> of conformance". Method-name-1 of the marked line, STORE-IT, is
      *> no inherited name, and literal-1, "PUTV", is one. The parameter
      *> is that of the inherited method, so the method overrides it (an
      *> exception is no part of the method resolution signature,
      *> §2023:9.3.5.3), but it may raise EC-USER-X, and the inherited
      *> method raises nothing.
      *> Fails if only method-name-1 is compared with the inherited
      *> names.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASOXM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ASOXB
           CLASS ASOXS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE ASOXB.
       01 N PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE ASOXS "NEW" RETURNING O
           INVOKE O "PUTV" USING N
           STOP RUN.
       END PROGRAM ASOXM.
       IDENTIFICATION DIVISION.
       CLASS-ID. ASOXB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. PUTV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY "BASE".
       END METHOD PUTV.
       END OBJECT.
       END CLASS ASOXB.
       IDENTIFICATION DIVISION.
       CLASS-ID. ASOXS INHERITS FROM ASOXB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ASOXB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. STORE-IT AS "PUTV" OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V RAISING EC-USER-X.
           DISPLAY "SUB".
       END METHOD STORE-IT.
       END OBJECT.
       END CLASS ASOXS.
