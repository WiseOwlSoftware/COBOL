      *>--- conformance-case
      *> id: any-length-not-in-the-header-of-a-method-ok
      *> rules: [SR-13.18.2.3-3, 2014-SR-13.18.2.2-3,
      *>    2002-SR-13.16.2.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of any-length-not-in-the-header-of-a-method: the
      *> subject is the formal parameter.
       IDENTIFICATION DIVISION.
       CLASS-ID. R7AALC1 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. R7AALM.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X ANY LENGTH.
       01  K PIC X(3).
       PROCEDURE DIVISION USING L.
       MAIN-P.
           GOBACK.
       END METHOD R7AALM.
       END OBJECT.
       END CLASS R7AALC1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7AALP1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "RUN"
           STOP RUN.
       END PROGRAM R7AALP1.
