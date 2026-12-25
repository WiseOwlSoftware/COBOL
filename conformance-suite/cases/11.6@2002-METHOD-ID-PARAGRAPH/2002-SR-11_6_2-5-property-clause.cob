      *>--- conformance-case
      *> id: 2002-SR-11_6_2-5-property-clause
      *> rules: [2002-SR-11.6.2-5, 2014-SR-11.7.2-5, SR-11.7.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: 2002-SR-11_6_2-5-property-clause-control
      *> source-format: fixed
      *>---
      *> The object item cnt has the PROPERTY clause beside an explicit
      *> GET PROPERTY cnt method.
       IDENTIFICATION DIVISION.
       CLASS-ID. Counter INHERITS Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 cnt PIC 9(3) PROPERTY VALUE 42.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GET PROPERTY cnt.
       DATA DIVISION.
       LINKAGE SECTION.
       01 val PIC 9(3).
       PROCEDURE DIVISION RETURNING val.
           COMPUTE val = cnt + 1
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS Counter.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Counter
           PROPERTY cnt.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 obj USAGE OBJECT REFERENCE Counter.
       01 res PIC 9(3).
       01 res-x PIC X(3).
       PROCEDURE DIVISION.
           INVOKE Counter "New" RETURNING obj
           MOVE cnt OF obj TO res
           MOVE res TO res-x
           DISPLAY res-x
           STOP RUN.
       END PROGRAM MAINP.
