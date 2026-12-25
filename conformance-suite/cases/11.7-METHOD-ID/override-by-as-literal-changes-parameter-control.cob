      *>--- conformance-case
      *> id: override-by-as-literal-changes-parameter-control
      *> rules: [SR-11.7.3-9, 2014-SR-11.7.2-9, 2002-SR-11.6.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:11.7.3 SR9 (§2014:11.7.2 SR9, §2002:11.6.2 SR9): "If
      *> method-name-1 or literal-1 is the same as a method-name
      *> inherited or implemented by the containing definition, the
      *> parameter declarations, returning item, and exceptions that may
      *> be raised on the procedure division header shall obey the rules
      *> of conformance". Literal-1 of the method STORE-IT is the
      *> inherited name, and its parameter is described as that of the
      *> inherited method.
      *> The control of override-by-as-literal-changes-parameter. The
      *> method overrides PUTV, so the invocation through a reference of
      *> the superclass runs it. Fails if BASE is displayed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ASOVMK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ASOVBK
           CLASS ASOVSK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE ASOVBK.
       01 N PIC 9(4) VALUE 1234.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE ASOVSK "NEW" RETURNING O
           INVOKE O "PUTV" USING N
           STOP RUN.
       END PROGRAM ASOVMK.
       IDENTIFICATION DIVISION.
       CLASS-ID. ASOVBK INHERITS FROM BASE.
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
       END CLASS ASOVBK.
       IDENTIFICATION DIVISION.
       CLASS-ID. ASOVSK INHERITS FROM ASOVBK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ASOVBK.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. STORE-IT AS "PUTV" OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 V PIC 9(4).
       PROCEDURE DIVISION USING V.
           DISPLAY "SUB".
       END METHOD STORE-IT.
       END OBJECT.
       END CLASS ASOVSK.
