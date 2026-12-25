      *>--- conformance-case
      *> id: l1c19-object-implements-not-in-class-repository-control
      *> rules: [SR-11.8.3-1, 2014-SR-11.8.2-1, 2002-SR-11.7.2-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c19-object-implements-not-in-class-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C19LK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1C19NK
           INTERFACE L1C19MK.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1C19LK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C19MK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE L1C19MK.

       IDENTIFICATION DIVISION.
       CLASS-ID. L1C19NK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C19MK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS L1C19MK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "OBJECT SPEAKS".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS L1C19NK.
