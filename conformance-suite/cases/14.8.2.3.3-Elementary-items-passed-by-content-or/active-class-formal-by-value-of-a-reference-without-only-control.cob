      *>--- conformance-case
      *> id: active-class-formal-by-value-of-a-reference-without-only-control
      *> rules: [2002-SR-14.7.1.2.2-2, 2014-SR-14.8.1.2.2-2,
      *>    GR-14.8.2.3.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> active-class-formal-by-value-of-a-reference-without-only: the
      *> argument is described with ONLY.
       IDENTIFICATION DIVISION.
       CLASS-ID. D3P7OKC INHERITS FROM BASE.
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
       END OBJECT.
       END CLASS D3P7OKC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. D3P7OMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS D3P7OKC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R USAGE OBJECT REFERENCE D3P7OKC ONLY.
       01 X USAGE OBJECT REFERENCE D3P7OKC.
       01 AO USAGE OBJECT REFERENCE D3P7OKC ONLY.
       PROCEDURE DIVISION.
       P1.
           INVOKE D3P7OKC "NEW" RETURNING R
           SET X TO R
           SET AO TO R
           INVOKE R "MV" USING BY VALUE AO
           STOP RUN.
       END PROGRAM D3P7OMC.
