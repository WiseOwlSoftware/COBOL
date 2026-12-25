      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-16
      *> rules: [2014-SR-14.9.22.2-16, 2002-SR-14.8.22.2-16,
      *>    SR-14.9.23.3-16]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2014-SR-14_9_22_2-16-control
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> §2014:14.9.22.2 SR16: "If literal-2 or its corresponding
      *> formal parameter is specified with the BY VALUE phrase,
      *> literal-2 shall be a numeric literal."
      *> The INVOKE statement has no BY VALUE phrase. The formal
      *> parameter has it, and the literal is alphanumeric.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       CLASS-ID. BVFORM INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. BYVAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LN PIC S9(4) BINARY.
       PROCEDURE DIVISION USING BY VALUE LN.
           IF LN = 12
               DISPLAY "BYVAL 12"
           END-IF
           GOBACK.
       END METHOD BYVAL.
       END OBJECT.
       END CLASS BVFORM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BVFORMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BVFORM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE BVFORM.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE BVFORM "NEW" RETURNING O
<<         INVOKE O "BYVAL" USING "AB"
           STOP RUN.
       END PROGRAM BVFORMP.
