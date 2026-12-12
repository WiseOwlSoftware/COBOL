*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1425-object-view-below-2002
*> rules: [FMT-8.4.3.5.2]
*> portable: unverified
*>---
      *> kb/Work PB1425 - the object-view (ISO 8.4.3.1.2 Format 5, 8.4.3.5) is object-orientation surface
      *> introduced with COBOL-2002 (constructs.json object-view-2002: A.4.10 does not list it among the
      *> optional OO elements, Annex E's 2014->2023 delta does not list it). The program uses no other
      *> OO construct, so the COBOL0900 below names the object-view itself; the positive twin is
      *> conformance-suite/cases/8.4.3.1-Identifier/pb1425_object_view.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425W0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC 9.
       01 Y PIC 9.
       PROCEDURE DIVISION.
           SET X TO Y AS UNIVERSAL.
           STOP RUN.
       END PROGRAM PB1425W0.
*>--- test
*> id: pb1425-object-view-interface-phrase
*> rules: [FMT-8.4.3.5.2]
*> portable: unverified
*>---
      *> kb/Work PB1425 - ISO 8.4.3.5.2: the object-view's AS phrase is ONE brace of three alternatives,
      *>   `[FACTORY OF] object-class-name-1 [ONLY]`, `interface-name-1` and `UNIVERSAL`; FACTORY OF and ONLY
      *>   belong to the class alternative alone, and GR6 states the interface reading with neither.
      *>   PB1425W3I is an interface, so `OU AS PB1425W3I ONLY` is refused (COBOL2872).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425W3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           INTERFACE PB1425W3I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OU USAGE OBJECT REFERENCE.
       01 OI USAGE OBJECT REFERENCE PB1425W3I.
       PROCEDURE DIVISION.
           SET OI TO OU AS PB1425W3I ONLY.
           STOP RUN.
       END PROGRAM PB1425W3.

       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB1425W3I.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
       END METHOD SPEAK.
       END INTERFACE PB1425W3I.
*>--- test
*> id: pb1425_object_view_unchecked
*> rules: [GR-8.4.3.5.4-4]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1425 - an object-view with EC-OO-CONFORMANCE NOT enabled. 14.8.1 NOTE 3: the
      *> object-view's run-time rules "are checked at runtime if exception condition EC-OO-CONFORMANCE is
      *> enabled"; no >>TURN enables it here, so 8.4.3.5.4 GR4's exact-class failure sets nothing and the
      *> view proceeds: OU references a PB1425UD, a subclass of PB1425UA, so `OU AS PB1425UA ONLY` does not
      *> conform (GR4: "not an object of object-class-name-1") but the object is still a PB1425UA and
      *> the program continues with it. Expected: DERIVED, then AFTER (no declarative, no termination).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425UA
           CLASS PB1425UD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OU USAGE OBJECT REFERENCE.
       01 OA USAGE OBJECT REFERENCE PB1425UA.
       PROCEDURE DIVISION.
           INVOKE PB1425UD "NEW" RETURNING OU.
           SET OA TO OU AS PB1425UA ONLY.
           INVOKE OA "SPEAK".
           DISPLAY "AFTER".
           GOBACK.
       END PROGRAM PB1425U.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425UA INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK.
       PROCEDURE DIVISION.
           DISPLAY "BASE".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS PB1425UA.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425UD INHERITS FROM PB1425UA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425UA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. SPEAK OVERRIDE.
       PROCEDURE DIVISION.
           DISPLAY "DERIVED".
       END METHOD SPEAK.
       END OBJECT.
       END CLASS PB1425UD.
*>--- test
*> id: pb1425-object-view-subject
*> rules: [SR-8.4.3.5.3-1]
*> portable: unverified
*>---
      *> kb/Work PB1425 - ISO 8.4.3.5.3 SR1: "Identifier-1 shall be of class object; the predefined object
      *>   references SUPER and NULL shall not be specified." N is a numeric item, not an object reference,
      *>   and NULL is named by the rule: both object-views are refused by SR1 (COBOL2870), never by the
      *>   reserved-word diagnostic AS used to draw.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425W1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 N PIC 9.
       PROCEDURE DIVISION.
           SET U TO N AS UNIVERSAL.
           SET U TO NULL AS UNIVERSAL.
           STOP RUN.
       END PROGRAM PB1425W1.
*>--- test
*> id: pb1425-object-view-receiving
*> rules: [SR-8.4.3.5.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1425 - ISO 8.4.3.5.3 SR2: "An object-view shall not be specified as a receiving operand."
      *>   The receiver of SET Format 5 and the RETURNING identifier of INVOKE are receiving operands, so
      *>   both object-views are refused by SR2 (COBOL2871), never by the reserved-word diagnostic AS
      *>   used to draw.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1425W2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1425W2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       01 D USAGE OBJECT REFERENCE PB1425W2C.
       PROCEDURE DIVISION.
           INVOKE PB1425W2C "NEW" RETURNING U AS PB1425W2C.
           SET U AS PB1425W2C TO D.
           STOP RUN.
       END PROGRAM PB1425W2.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1425W2C INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB1425W2C.
*>--- test
*> id: pb1551-object-view-initialize
*> rules: [SR-8.4.3.5.3-2]
*> portable: unverified
*>---
      *> kb/Work PB1551 - ISO 8.4.3.5.3 SR2: "An object-view shall not be
      *> specified as a receiving operand." (cite.py: OK 8.4.3.5.3 2))
      *> The view of a PLAIN name as INITIALIZE's identifier-1. INITIALIZE of
      *> an object reference is legal (it is set to null), so the view is the
      *> one violation; it used to be a parse error on AS (COBOL0901).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1551VM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1551VC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN-P.
           INITIALIZE U
           INITIALIZE U AS PB1551VC
           STOP RUN.
       END PROGRAM PB1551VM.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1551VC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       END CLASS PB1551VC.
