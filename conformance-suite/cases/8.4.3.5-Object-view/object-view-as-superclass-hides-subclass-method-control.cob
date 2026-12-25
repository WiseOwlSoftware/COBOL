      *>--- conformance-case
      *> id: object-view-as-superclass-hides-subclass-method-control
      *> rules: [2002-GR-8.4.2.5.3-1, 2014-GR-8.4.2.5.3-1,
      *>    GR-8.4.3.5.4-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> object-view-as-superclass-hides-subclass-method: the same
      *> program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVSUPM-C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OVSUPA
           CLASS OVSUPD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 W PIC X(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           INVOKE OVSUPD "NEW" RETURNING U
           INVOKE U AS OVSUPD "GETNAME" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM OVSUPM-C.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVSUPA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS OVSUPA.
       IDENTIFICATION DIVISION.
       CLASS-ID. OVSUPD INHERITS FROM OVSUPA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS OVSUPA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GETNAME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-N PIC X(4).
       PROCEDURE DIVISION RETURNING LK-N.
           MOVE "DOG1" TO LK-N.
       END METHOD GETNAME.
       END OBJECT.
       END CLASS OVSUPD.
