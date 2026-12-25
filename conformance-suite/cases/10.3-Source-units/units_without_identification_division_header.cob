      *>--- conformance-case
      *> id: units_without_identification_division_header
      *> rules: [GR-10.3-p3, FMT-10.6.1, 2014-GR-10.3-p3,
      *>    2002-GR-10.2-p3, 2002-FMT-11.1.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO/IEC 1989:2023 §2023:10.3 p3 (GR-10.3-p3): "The beginning of
      *> a division is indicated by its division header or, in the case
      *> of the identification division when its header is omitted, by
      *> one of the paragraph headers permitted in the identification
      *> division."
      *> A function, an interface and a class each begin with their ID
      *> paragraph, the identification division header omitted.
       FUNCTION-ID. S12FN.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(2).
       PROCEDURE DIVISION RETURNING R.
           MOVE "FN" TO R.
           GOBACK.
       END FUNCTION S12FN.
       PROGRAM-ID. S12CF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S12X
           CLASS S12Y
           INTERFACE S12IF
           FUNCTION S12FN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X USAGE OBJECT REFERENCE S12X.
       01 Y USAGE OBJECT REFERENCE S12Y.
       01 I USAGE OBJECT REFERENCE S12IF.
       01 W PIC X(2).
       PROCEDURE DIVISION.
           INVOKE S12X "NEW" RETURNING X.
           INVOKE S12Y "NEW" RETURNING Y.
           SET I TO X.
           INVOKE I "HI".
           SET I TO Y.
           INVOKE I "HI".
           MOVE FUNCTION S12FN TO W.
           DISPLAY W.
           STOP RUN.
       END PROGRAM S12CF.
       INTERFACE-ID. S12IF.
       PROCEDURE DIVISION.
       METHOD-ID. HI.
       PROCEDURE DIVISION.
       END METHOD HI.
       END INTERFACE S12IF.
       CLASS-ID. S12X INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE S12IF.
       OBJECT. IMPLEMENTS S12IF.
       PROCEDURE DIVISION.
       METHOD-ID. HI.
       PROCEDURE DIVISION.
           DISPLAY "X".
       END METHOD HI.
       END OBJECT.
       END CLASS S12X.
       CLASS-ID. S12Y INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE S12IF.
       OBJECT. IMPLEMENTS S12IF.
       PROCEDURE DIVISION.
       METHOD-ID. HI.
       PROCEDURE DIVISION.
           DISPLAY "Y".
       END METHOD HI.
       END OBJECT.
       END CLASS S12Y.
