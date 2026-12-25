      *>--- conformance-case
      *> id: property_set_accessor_overridden_without_final
      *> rules: [2002-GR-13.16.40.3-3, 2014-GR-13.18.42.3-3,
      *>    GR-13.18.42.4-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of property-final-set-accessor-override-flagged: the
      *> same two classes without the FINAL phrase. The subclass
      *> overrides the implicit SET method of N, so MOVE 4 TO N OF A runs
      *> the overriding method.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1274UD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1274US
           PROPERTY N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A USAGE OBJECT REFERENCE PB1274US.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB1274US "NEW" RETURNING A
           MOVE 4 TO N OF A
           STOP RUN.
       END PROGRAM PB1274UD.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274UB INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 1 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB1274UB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB1274US INHERITS FROM PB1274UB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB1274UB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. SET PROPERTY N OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK PIC 9.
       PROCEDURE DIVISION USING LK.
       MAIN.
           IF LK = 4 DISPLAY "OVERRIDDEN SET" END-IF.
       END METHOD.
       END OBJECT.
       END CLASS PB1274US.
