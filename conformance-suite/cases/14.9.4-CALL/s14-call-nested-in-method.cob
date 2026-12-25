      *>--- conformance-case
      *> id: s14-call-nested-in-method
      *> rules: [2002-SR-14.8.4.2-12, 2014-SR-14.9.4.2-13,
      *>    SR-14.9.4.3-13]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: s14-call-nested-in-method-ok
      *> source-format: fixed
      *>---
      *> §2023:14.9.4.3 SR13: NESTED is written in a program definition
      *> only; the marked line stands in a method. A NESTED CALL there can
      *> name no contained or common program either.
       IDENTIFICATION DIVISION.
       CLASS-ID. S14NMTC.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       PROCEDURE DIVISION.
       P1.
<<         CALL "S14NMTS" AS NESTED
           GOBACK.
       END METHOD M1.
       END FACTORY.
       END CLASS S14NMTC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NMTM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S14NMTC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE S14NMTC "M1"
           STOP RUN.
       END PROGRAM S14NMTM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14NMTS.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "SUB"
           GOBACK.
       END PROGRAM S14NMTS.
