      *>--- conformance-case
      *> id: pb7811-override-group-parameter
      *> rules: [2014-SR-11.7.2-3, SR-11.7.3-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: pb7811-override-group-parameter-control
      *> source-format: fixed
      *>---
      *> kb/Work PB7811 - the method resolution signature has the
      *> PICTURE clause of each parameter (§2014:9.3.5.2 6),
      *> §2023:9.3.5.3 6)). S7B's M has a group formal, which has
      *> none, and the inherited M a PIC X(4) one. The two conform
      *> (SR9), and the OVERRIDE names no method of the same
      *> signature (§2014:11.7.2 SR3, §2023:11.7.3 SR3): COBOL0838.
      *> pb7810_search_two_superclasses declares the same pair
      *> without OVERRIDE.
       IDENTIFICATION DIVISION.
       CLASS-ID. S7A INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "A-M".
       END METHOD M.
       END OBJECT.
       END CLASS S7A.
       IDENTIFICATION DIVISION.
       CLASS-ID. S7B INHERITS S7A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S7A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. M OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "B-M".
       END METHOD M.
       END OBJECT.
       END CLASS S7B.
