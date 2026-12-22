      *>--- conformance-case
      *> id: pb7686_inherited_prototype_active_class
      *> rules: [2002-GR-9.3.7.1.2-5, 2002-GR-11.7.3-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB7686. The prototype ME returns ACTIVE-CLASS and is
      *> declared in LOWER1; OWN implements UPPER1, which inherits
      *> LOWER1, so OWN implements both (§2002:11.7.3 GR2b). Both
      *> returning items are ACTIVE-CLASS, which §2002:9.3.7.1.2 GR5
      *> admits. ME through the interface returns the object itself.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. LOWER1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
       END METHOD ME.
       END INTERFACE LOWER1.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. UPPER1 INHERITS FROM LOWER1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE LOWER1.
       PROCEDURE DIVISION.
       END INTERFACE UPPER1.
       IDENTIFICATION DIVISION.
       CLASS-ID. OWN INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE UPPER1.
       OBJECT. IMPLEMENTS UPPER1.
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
       END CLASS OWN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CMAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OWN
           INTERFACE UPPER1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE OWN.
       01 I USAGE OBJECT REFERENCE UPPER1.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE OWN "New" RETURNING O
           SET I TO O
           INVOKE I "ME" RETURNING U
           IF U = O DISPLAY "SAME" END-IF
           STOP RUN.
       END PROGRAM CMAIN.
