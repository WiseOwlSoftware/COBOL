      *>--- conformance-case
      *> id: pb6804_second_arm_overrides_new
      *> rules: [2002-GR-11.2.3-2, 2002-GR-11.6.3-2, 2002-GR-9.3.5-L2.2,
      *>    2002-SR-14.7.2.2-2]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6804 - the second arm of a diamond overrides the
      *> standard class BASE's NEW and FACTORYOBJECT and a method of a
      *> common superclass, each returning an ACTIVE-CLASS reference.
      *> P68D INHERITS FROM P68B P68C; P68B and P68C inherit P68A, which
      *> inherits BASE. A reference to P68C reaches a P68D object too.
      *> Each expected line is derived from the 2002 text:
      *> C-NEW / C OBJ - P68C's NEW (11.6.3 GR2: the override is the
      *>   method of P68C); its SUPER "NEW" ignores P68C's methods
      *>   (8.4.2.8.3 GR3), so BASE's NEW creates the object.
      *> C-ME / C2 OBJ - P68C's ME, which returns SELF.
      *> C-FO / F OBJ - P68C's FACTORYOBJECT; its SUPER reaches BASE's,
      *>   which returns P68C's factory, so NEW through F is P68C's NEW
      *>   again: C-NEW / C3 OBJ.
      *> B-NEW / D OBJ - P68D's NEW: 9.3.5 GRL2.2 inspects P68B, then
      *>   P68A and BASE (upward from P68B), then P68C, so P68B's NEW
      *>   is bound; its SUPER ignores P68B and P68D (8.4.2.8.3 GR3) and
      *>   finds BASE's NEW before P68C's, so nothing else displays.
      *> B-ME / D2 OBJ - P68D's ME through a P68C reference is P68B's.
      *> F2 OBJ - P68D's FACTORYOBJECT is BASE's (neither P68B nor P68A
      *>   overrides it, and BASE comes before P68C), so nothing
      *>   displays; F2 is P68D's factory, and NEW through it is P68B's
      *>   NEW: B-NEW / D3 OBJ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P68MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P68C
           CLASS P68D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D USAGE OBJECT REFERENCE P68D.
       01 C USAGE OBJECT REFERENCE P68C.
       01 C2 USAGE OBJECT REFERENCE P68C.
       01 F USAGE OBJECT REFERENCE FACTORY OF P68C.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE P68C "NEW" RETURNING C.
           IF C = NULL DISPLAY "C NULL" ELSE DISPLAY "C OBJ".
           INVOKE C "ME" RETURNING C2.
           IF C2 = NULL DISPLAY "C2 NULL" ELSE DISPLAY "C2 OBJ".
           INVOKE C "FACTORYOBJECT" RETURNING F.
           IF F = NULL DISPLAY "F NULL" ELSE DISPLAY "F OBJ".
           INVOKE F "NEW" RETURNING C.
           IF C = NULL DISPLAY "C3 NULL" ELSE DISPLAY "C3 OBJ".
           INVOKE P68D "NEW" RETURNING D.
           IF D = NULL DISPLAY "D NULL" ELSE DISPLAY "D OBJ".
           SET C TO D.
           INVOKE C "ME" RETURNING C2.
           IF C2 = NULL DISPLAY "D2 NULL" ELSE DISPLAY "D2 OBJ".
           INVOKE C "FACTORYOBJECT" RETURNING F.
           IF F = NULL DISPLAY "F2 NULL" ELSE DISPLAY "F2 OBJ".
           INVOKE F "NEW" RETURNING C.
           IF C = NULL DISPLAY "D3 NULL" ELSE DISPLAY "D3 OBJ".
           STOP RUN.
       END PROGRAM P68MAIN.

       IDENTIFICATION DIVISION.
       CLASS-ID. P68A INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ME.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "A-ME".
           SET R TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS P68A.

       IDENTIFICATION DIVISION.
       CLASS-ID. P68B INHERITS FROM P68A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P68A.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. NEW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "B-NEW".
           INVOKE SUPER "NEW" RETURNING R.
       END METHOD NEW.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ME OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "B-ME".
           SET R TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS P68B.

       IDENTIFICATION DIVISION.
       CLASS-ID. P68C INHERITS FROM P68A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P68A.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. NEW OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "C-NEW".
           INVOKE SUPER "NEW" RETURNING R.
       END METHOD NEW.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. FACTORYOBJECT OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "C-FO".
           INVOKE SUPER "FACTORYOBJECT" RETURNING R.
       END METHOD FACTORYOBJECT.
       METHOD-ID. ME OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "C-ME".
           SET R TO SELF.
       END METHOD ME.
       END OBJECT.
       END CLASS P68C.

       IDENTIFICATION DIVISION.
       CLASS-ID. P68D INHERITS FROM P68B P68C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P68B
           CLASS P68C.
       END CLASS P68D.
