      *>--- conformance-case
      *> id: 2002-SR-11_6_2-5-property-clause-control
      *> rules: [2002-SR-11.6.2-5, 2014-SR-11.7.2-5, SR-11.7.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-SR-11_6_2-5-property-clause:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       CLASS-ID. CounterK INHERITS Base.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Base.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 cnt PIC 9(3) VALUE 42.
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
       END CLASS CounterK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CounterK
           PROPERTY cnt.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 obj USAGE OBJECT REFERENCE CounterK.
       01 res PIC 9(3).
       01 res-x PIC X(3).
       PROCEDURE DIVISION.
           INVOKE CounterK "New" RETURNING obj
           MOVE cnt OF obj TO res
           MOVE res TO res-x
           DISPLAY res-x
           STOP RUN.
       END PROGRAM MAINPK.
