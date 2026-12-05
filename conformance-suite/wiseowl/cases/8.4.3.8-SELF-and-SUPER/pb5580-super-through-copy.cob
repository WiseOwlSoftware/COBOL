      *>--- conformance-case
      *> id: pb5580-super-through-copy
      *> rules: [GR-8.4.3.8.4-4]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB5580 (decision 2026-12-03 and its 2026-12-05 addendum,
      *> docs/OO_DESIGN.md): P58SC INHERITS FROM P58SA P58SB, both of
      *> which inherit BASE, and P58SA overrides FactoryObject. In
      *> P58SC's ASKC, P58SB OF SUPER "FactoryObject" searches only
      *> P58SB's methods (2002 8.4.2.8.3 GR4), so it selects BASE's
      *> FactoryObject, but in a P58SC object the method below P58SC
      *> is P58SA's override. A SUPER the derivation does not reach
      *> runs the selected method's body directly, and the runtime's
      *> BASE has no such body to run: refused COBOL8991.
       IDENTIFICATION DIVISION.
       CLASS-ID. P58SA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. FactoryObject OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           DISPLAY "A-FO".
           SET R TO NULL.
       END METHOD FactoryObject.
       END OBJECT.
       END CLASS P58SA.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58SB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS P58SB.

       IDENTIFICATION DIVISION.
       CLASS-ID. P58SC INHERITS FROM P58SA P58SB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P58SA
           CLASS P58SB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. ASKC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R USAGE OBJECT REFERENCE FACTORY OF ACTIVE-CLASS.
       PROCEDURE DIVISION RETURNING R.
           INVOKE P58SB OF SUPER "FactoryObject" RETURNING R.
       END METHOD ASKC.
       END OBJECT.
       END CLASS P58SC.
