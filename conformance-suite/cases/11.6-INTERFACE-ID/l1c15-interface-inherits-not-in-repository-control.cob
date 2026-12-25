      *>--- conformance-case
      *> id: l1c15-interface-inherits-not-in-repository-control
      *> rules: [SR-11.6.3-2, SR-8.4.6.4-p3, 2014-SR-11.6.2-2,
      *>    2002-SR-11.5.2-2, 2002-SR-8.4.5.3-p3, 2014-SR-8.4.5.3-p3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of l1c15-interface-inherits-not-in-repository:
      *> the same program without the violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C15PK.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       END PROGRAM L1C15PK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C15PAK.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE L1C15PAK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C15PCK.
       PROCEDURE DIVISION.
       METHOD-ID. WALK.
       PROCEDURE DIVISION.
       END METHOD WALK.
       END INTERFACE L1C15PCK.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. L1C15PBK INHERITS FROM L1C15PAK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE L1C15PAK.
       END INTERFACE L1C15PBK.
