      *>--- conformance-case
      *> id: class_rounding_mode_applies_to_its_methods
      *> rules: [2014-GR-11.9.3-1, GR-11.9.4-1]
      *> accept: {from: 2014}
      *> requires: [A.3-9, A.3-14]
      *> source-format: fixed
      *>---
      *> §2023:11.9.4 GR1 (§2014:11.9.3 GR1): "The clauses in the
      *> OPTIONS paragraph apply to the source element in which they
      *> are specified and to all source elements contained in that
      *> source element unless overridden by a clause in an OPTIONS
      *> paragraph in a contained source element." The source element
      *> is a class whose clause says NEAREST-EVEN: 2.5 is rounded to 2
      *> in FM, a method of the factory, and in OM, a method of the
      *> object, which have no OPTIONS paragraph. FOWN and OOWN have a
      *> clause of their own, NEAREST-AWAY-FROM-ZERO: 3. Fails if a
      *> method starts from the default mode (FM and OM 3), or if the
      *> clause of the class governs a method that has one (FOWN and
      *> OOWN 2).
       IDENTIFICATION DIVISION.
       CLASS-ID. CRMC INHERITS FROM BASE.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-EVEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       FACTORY.
       PROCEDURE DIVISION.
       METHOD-ID. FM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9 VALUE 0.
       01 R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = 2.5
           MOVE R TO R-E
           DISPLAY "FM " R-E.
       END METHOD FM.
       METHOD-ID. FOWN.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9 VALUE 0.
       01 R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = 2.5
           MOVE R TO R-E
           DISPLAY "FOWN " R-E.
       END METHOD FOWN.
       END FACTORY.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. OM.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9 VALUE 0.
       01 R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = 2.5
           MOVE R TO R-E
           DISPLAY "OM " R-E.
       END METHOD OM.
       METHOD-ID. OOWN.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 R PIC 9 VALUE 0.
       01 R-E PIC X.
       PROCEDURE DIVISION.
           COMPUTE R ROUNDED = 2.5
           MOVE R TO R-E
           DISPLAY "OOWN " R-E.
       END METHOD OOWN.
       END OBJECT.
       END CLASS CRMC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CRMP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CRMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CRMC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE CRMC "FM"
           INVOKE CRMC "FOWN"
           INVOKE CRMC "NEW" RETURNING O
           INVOKE O "OM"
           INVOKE O "OOWN"
           STOP RUN.
       END PROGRAM CRMP.
