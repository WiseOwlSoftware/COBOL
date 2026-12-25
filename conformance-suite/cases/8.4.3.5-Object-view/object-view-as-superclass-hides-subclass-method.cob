      *>--- conformance-case
      *> id: object-view-as-superclass-hides-subclass-method
      *> rules: [2002-GR-8.4.2.5.3-1, 2014-GR-8.4.2.5.3-1,
      *>    GR-8.4.3.5.4-1]
      *> flag: {kind: syntax, at: {from: 2002}, why: "the general
      *>    rule gives identifier-1 the description that the syntax
      *>    rules of INVOKE are applied to"}
      *> control: object-view-as-superclass-hides-subclass-method-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.3.5.4 GR1 (§2002:8.4.2.5.3 GR1, §2014:8.4.2.5.3
      *> GR1): "This reference of identifier-1 is treated at
      *> compile-time as though it had the description specified by the
      *> AS phrase."
      *> The description is that of a reference of the class OVSUPA.
      *> §2023:14.9.23.3 SR4b: "literal-1 shall be the name of a method
      *> contained in the instance interface of that
      *> object-class-name". GETNAME is a method of the subclass OVSUPD
      *> alone, so the marked line is refused although U is universal
      *> and holds an object of OVSUPD. Fails if the method is looked
      *> for only when the program runs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OVSUPM.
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
<<         INVOKE U AS OVSUPA "GETNAME" RETURNING W
           DISPLAY W
           STOP RUN.
       END PROGRAM OVSUPM.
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
