      *>--- conformance-case
      *> id: pb7813-final-method-of-same-signature
      *> rules: [2002-SR-11.6.2-3, 2014-SR-11.7.2-3, SR-11.7.3-3,
      *>    2002-GR-11.6.3-3, 2014-GR-11.7.3-3, GR-11.7.4-3]
      *> flag: {kind: syntax, at: {from: 2002},
      *>    why: "the violation stands in the source text of the paragraph"}
      *> control: pb7813-final-method-of-same-signature-control
      *> source-format: fixed
      *>---
      *> kb/Work PB7813 - Q6A's M is FINAL with a PIC X(4) formal.
      *> Q6I inherits Q6A and has no M; Q6S inherits Q6I and
      *> declares M OVERRIDE with a PIC X(4) formal, the signature
      *> of Q6A's: "The method in the superclass shall not be
      *> defined with the FINAL clause".
       IDENTIFICATION DIVISION.
       CLASS-ID. Q6A INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M IS FINAL.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q6A.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q6I INHERITS Q6A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6A.
       END CLASS Q6I.
       IDENTIFICATION DIVISION.
       CLASS-ID. Q6S INHERITS Q6I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6I.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "S-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q6S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBQ6S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE Q6S.
       PROCEDURE DIVISION.
           INVOKE Q6S "NEW" RETURNING O
           STOP RUN.
       END PROGRAM PBQ6S.
