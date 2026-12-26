      *>--- conformance-case
      *> id: active-class-formal-by-value-of-a-class-reference-control
      *> rules: [2002-SR-14.7.1.2.2-1, 2014-SR-14.8.1.2.2-1,
      *>    GR-14.8.2.3.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> active-class-formal-by-value-of-a-class-reference: the
      *> argument is an ACTIVE-CLASS reference.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3P7AKC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. MV.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION USING BY VALUE P.
           DISPLAY "MV"
           GOBACK.
       END METHOD MV.
       IDENTIFICATION DIVISION.
       METHOD-ID. N.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 A USAGE OBJECT REFERENCE ACTIVE-CLASS.
       01 Q USAGE OBJECT REFERENCE D3P7AKC.
       PROCEDURE DIVISION.
           SET A TO SELF
           SET Q TO SELF
           INVOKE SELF "MV" USING BY VALUE A
           GOBACK.
       END METHOD N.
       END OBJECT.
       END CLASS D3P7AKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7AMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D3P7AKC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE D3P7AKC ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE D3P7AKC "NEW" RETURNING R
           INVOKE R "N"
           STOP RUN.
       END PROGRAM D3P7AMC.
