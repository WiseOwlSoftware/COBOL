      *>--- conformance-case
      *> id: 2014-SR-14_9_22_2-16-control
      *> rules: [2014-SR-14.9.22.2-16, 2002-SR-14.8.22.2-16,
      *>    SR-14.9.23.3-16]
      *> accept: {from: 2002}
      *> requires: [A.3-15]
      *> source-format: fixed
      *>---
      *> The control of 2014-SR-14_9_22_2-16: the same program without
      *> the violation, the literal is numeric.
       IDENTIFICATION DIVISION.
       CLASS-ID. BVFORMK INHERITS FROM BASE.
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
       END CLASS BVFORMK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BVFORMPK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BVFORMK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE BVFORMK.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE BVFORMK "NEW" RETURNING O
           INVOKE O "BYVAL" USING 12
           STOP RUN.
       END PROGRAM BVFORMPK.
