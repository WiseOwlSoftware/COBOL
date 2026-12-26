      *>--- conformance-case
      *> id: method_condition_name_hides_the_object_s
      *> rules: [GR-11.7.4-5, 2014-GR-11.7.3-5, 2002-GR-11.6.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:11.7.4 GR5 (§2014:11.7.3 GR5, §2002:11.6.3 GR5): "If a
      *> given user-defined word is defined in the data division of
      *> this method definition and in the data division of the
      *> containing object definition, the use of that word in this
      *> method refers to the declaration in this method."
      *> The word is the condition-name K. In the object it is true,
      *> F = 1. The method SHOWK has a K of its own, true when G is 3,
      *> and G is 2: K is false. SET K TO TRUE then gives G the value
      *> 3 and leaves F as it is. The method SHOWOBJ has no K, so its
      *> K is that of the object, still true.
      *> Fails if a condition-name is looked for in the object first:
      *> K is true in SHOWK, and SET K leaves G at 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNHIDEP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CNHIDEC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OBJ USAGE OBJECT REFERENCE CNHIDEC.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE CNHIDEC "NEW" RETURNING OBJ
           INVOKE OBJ "SHOWK"
           INVOKE OBJ "SHOWOBJ"
           STOP RUN.
       END PROGRAM CNHIDEP.
       IDENTIFICATION DIVISION.
       CLASS-ID. CNHIDEC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  F PIC 9 VALUE 1.
           88  K VALUE 1.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWK.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  G PIC 9 VALUE 2.
           88  K VALUE 3.
       PROCEDURE DIVISION.
       SHOW-P.
           IF K
               DISPLAY "K OF THE OBJECT"
           ELSE
               DISPLAY "K OF THE METHOD"
           END-IF
           SET K TO TRUE
           IF G = 3
               DISPLAY "SET IN THE METHOD"
           ELSE
               DISPLAY "NOT SET IN THE METHOD"
           END-IF
           GOBACK.
       END METHOD SHOWK.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOWOBJ.
       PROCEDURE DIVISION.
       SHOW-P.
           IF K
               DISPLAY "K OF THE OBJECT IS TRUE"
           ELSE
               DISPLAY "K OF THE OBJECT IS FALSE"
           END-IF
           GOBACK.
       END METHOD SHOWOBJ.
       END OBJECT.
       END CLASS CNHIDEC.
