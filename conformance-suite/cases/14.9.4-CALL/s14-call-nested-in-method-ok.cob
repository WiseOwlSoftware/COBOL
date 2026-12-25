      *>--- conformance-case
      *> id: s14-call-nested-in-method-ok
      *> rules: [2002-SR-14.8.4.2-12, 2014-SR-14.9.4.2-13,
      *>    SR-14.9.4.3-13]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of s14-call-nested-in-method:
      *> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14NMTC-C.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P1.
           CALL "S14NMTS-C"
           GOBACK.
       END METHOD M1.
       END FACTORY.
       END CLASS S14NMTC-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NMTM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14NMTC-C.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S14NMTC-C "M1"
           STOP RUN.
       END PROGRAM S14NMTM-C.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NMTS-C.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SUB"
           GOBACK.
       END PROGRAM S14NMTS-C.
