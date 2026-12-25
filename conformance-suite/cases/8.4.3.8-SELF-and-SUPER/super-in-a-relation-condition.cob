      *>--- conformance-case
      *> id: super-in-a-relation-condition
      *> rules: [2002-SR-8.4.2.8.2-3, 2014-SR-8.4.2.8.2-3,
      *>    SR-8.4.3.8.3-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: super-in-a-relation-condition-control
      *>---
      *> §2023:8.4.3.8.3 SR3: "SUPER may be specified only as the object
      *> in an object-property identifier or as the object used to
      *> invoke a method with the INVOKE statement or an inline
      *> invocation of a method." The marked line compares it.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUPREL INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET O TO SELF.
<<         IF O = SUPER
               DISPLAY "SAME"
           END-IF.
       END METHOD M.
       END OBJECT.
       END CLASS SUPREL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUPRELM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUPREL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE SUPREL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE SUPREL "NEW" RETURNING R.
           INVOKE R "M".
           STOP RUN.
       END PROGRAM SUPRELM.
