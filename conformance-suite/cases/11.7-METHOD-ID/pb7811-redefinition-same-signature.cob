      *>--- conformance-case
      *> id: pb7811-redefinition-same-signature
      *> rules: [2014-SR-11.7.2-4, SR-11.7.3-4, 2002-SR-11.6.2-4]
      *> source-format: fixed
      *>---
      *> kb/Work PB7811 - S8B's M has the parameters of the
      *> inherited M, described by the same clauses, and no
      *> OVERRIDE phrase: "no inherited method shall have the same
      *> method resolution signature as the method declared by this
      *> method definition" (§2014:11.7.2 SR4 a), §2023:11.7.3 SR4
      *> a)); at COBOL-2002 the same name is enough (§2002:11.6.2
      *> SR4 a)). COBOL0837.
       IDENTIFICATION DIVISION.
       CLASS-ID. S8A INHERITS BASE.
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
       END CLASS S8A.
       IDENTIFICATION DIVISION.
       CLASS-ID. S8B INHERITS S8A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S8A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "B-M".
       END METHOD M.
       END OBJECT.
       END CLASS S8B.
