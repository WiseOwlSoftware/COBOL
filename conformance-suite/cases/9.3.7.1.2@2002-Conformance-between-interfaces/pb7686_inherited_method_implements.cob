      *>--- conformance-case
      *> id: pb7686_inherited_method_implements
      *> rules: [2002-GR-9.3.7.1.2-5, 2002-GR-11.7.3-2,
      *>    2014-GR-9.3.8.1.2-p1, 2014-GR-9.3.8.1.1-p1,
      *>    2002-GR-9.3.7.1.1-p1, 2014-SR-11.8.2-2, 2002-SR-11.7.2-2,
      *>    SR-11.8.3-2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7686. SUBB implements IFA with the method ME it
      *> inherits from SUPA, which does not implement IFA. SUBC
      *> inherits SUBB, so its objects implement IFA (§2002:11.7.3
      *> GR2c), and overrides ME. ME through the interface runs the
      *> method of the object's class and returns the object.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IFA.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
       END METHOD ME.
       END INTERFACE IFA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUPA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "ME"
           SET R TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS SUPA.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUBB INHERITS FROM SUPA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUPA
           INTERFACE IFA.
       OBJECT. IMPLEMENTS IFA.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS SUBB.
       IDENTIFICATION DIVISION.
       CLASS-ID. SUBC INHERITS FROM SUBB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUBB.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ME OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "C ME"
           SET R TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS SUBC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SUBB CLASS SUBC
           INTERFACE IFA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE SUBB.
       01 C USAGE OBJECT REFERENCE SUBC.
       01 I USAGE OBJECT REFERENCE IFA.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE SUBB "New" RETURNING O
           SET I TO O
           INVOKE I "ME" RETURNING U
           IF U = O DISPLAY "SAME" END-IF
           INVOKE SUBC "New" RETURNING C
           SET I TO C
           INVOKE I "ME" RETURNING U
           IF U = C DISPLAY "SAME" END-IF
           STOP RUN.
       END PROGRAM EMAIN.
