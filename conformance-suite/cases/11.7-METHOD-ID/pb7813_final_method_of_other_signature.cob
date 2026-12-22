      *>--- conformance-case
      *> id: pb7813_final_method_of_other_signature
      *> rules: [2014-SR-11.7.2-3, 2014-SR-11.7.2-4, SR-11.7.3-3,
      *>    SR-11.7.3-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB7813 - "The FINAL clause indicates that this
      *> method shall not be overridden in any subclasses"
      *> (§2023:11.7.4 GR3, §2014:11.7.3 GR3), and a method
      *> overrides another when it has its method resolution
      *> signature. Q6A's M is FINAL with a PIC X(4) formal (A-M).
      *> Q6B inherits Q6A and declares M with a group formal of the
      *> same length (B-M), without OVERRIDE: another signature, so
      *> it overrides nothing. A Q6B object has both: EL binds A-M
      *> and GR B-M, by reference and by content, also through a
      *> Q6A reference that holds a Q6B.
      *> The refusal of a method of the same signature is
      *> pb7813-final-method-of-same-signature.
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
       CLASS-ID. Q6B INHERITS Q6A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "B-M".
       END METHOD M.
       END OBJECT.
       END CLASS Q6B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBQ6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS Q6A
           CLASS Q6B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4) VALUE "ELEM".
       01  EJ PIC X(4) JUSTIFIED VALUE "JUST".
       01  GR.
           05  GR1 PIC X(4) VALUE "GRUP".
       01  U USAGE OBJECT REFERENCE.
       01  A USAGE OBJECT REFERENCE Q6A.
       01  B USAGE OBJECT REFERENCE Q6B.
       PROCEDURE DIVISION.
           INVOKE Q6B "NEW" RETURNING B
           INVOKE B "M" USING EL
           INVOKE B "M" USING GR
           INVOKE B "M" USING BY CONTENT EL
           INVOKE B "M" USING BY CONTENT GR
           INVOKE Q6B "NEW" RETURNING A
           INVOKE A "M" USING EL
           INVOKE A "M" USING BY CONTENT GR
           STOP RUN.
       END PROGRAM PBQ6.
