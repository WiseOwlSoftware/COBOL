*>--- conformance-case
*> id: pb6909_use_exception_object_base
*> rules: [GR-14.9.49.4-14, 2014-GR-14.9.45.3-13]
*> accept: [2002, 2014]
*> source-format: free
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6909B.
      *> ISO/IEC 1989:2023 §2023:14.9.49.3 SR16: "Object-class-name-1
      *> shall be the name of a class specified in the REPOSITORY
      *> paragraph", and §2023:16.1 provides the standard class BASE, so
      *> USE AFTER EXCEPTION OBJECT BASE is legal.  §2023:14.9.49.4 GR14a
      *> selects it for "a factory object or instance object of
      *> object-class-name-1 or of a subclass of object-class-name-1".
      *> BASE's halves are the runtime's types, which the module does not
      *> declare (kb/Work PB6909 review R1-1).
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PBBKID
           CLASS PBBNON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       BASE-SEC SECTION.
           USE AFTER EXCEPTION OBJECT BASE.
       BASE-P.
           DISPLAY "BASE-HANDLER".
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
      *> 1. An INSTANCE object of PBBKID, a subclass of BASE.
           INVOKE PBBKID "NEW" RETURNING U.
           RAISE U.
           DISPLAY "AFTER-1".
      *> 2. The FACTORY object of PBBKID: a factory object of a
      *> subclass of BASE.
           SET U TO PBBKID.
           RAISE U.
           DISPLAY "AFTER-2".
      *> 3. The FACTORY object of PBBNON, which does not inherit from
      *> BASE: no declarative is selected, and §2023:14.6.13.1.5
      *> continues at the statement after the RAISE.
           SET U TO PBBNON.
           RAISE U.
           DISPLAY "AFTER-3".
           STOP RUN.
       END PROGRAM PB6909B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PBBKID INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PBBKID.

       IDENTIFICATION DIVISION.
       CLASS-ID. PBBNON.
       END CLASS PBBNON.
