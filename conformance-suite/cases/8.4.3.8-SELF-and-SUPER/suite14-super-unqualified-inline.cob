      *>--- conformance-case
      *> id: suite14-super-unqualified-inline
      *> rules: [2002-SR-8.4.2.8.2-5, 2014-SR-8.4.2.8.2-5,
      *>    SR-8.4.3.8.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: suite14_super_two_base_classes_control
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> §2014:8.4.2.8.2 SR5: "If the INHERITS clause of the containing
      *> class definition specifies more than one class-name,
      *> class-name-1 shall be specified." §2002:8.4.2.8.2 SR5 has the
      *> same words, §2023:8.4.3.8.3 SR5 the same rule. The SUPER of
      *> the marked inline method invocation names none of the two
      *> classes.
       IDENTIFICATION DIVISION.
       CLASS-ID. AW4A00E57 INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  PA PIC X(3) VALUE "PRP" PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. GV.
       DATA DIVISION.
       LINKAGE SECTION.
       01  L PIC X(3).
       PROCEDURE DIVISION RETURNING L.
       MAIN-P.
           MOVE "A-V" TO L.
       END METHOD GV.
       METHOD-ID. SHOW.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "SHOW OF A".
       END METHOD SHOW.
       END OBJECT.
       END CLASS AW4A00E57.
       IDENTIFICATION DIVISION.
       CLASS-ID. BW4A00E57.
       END CLASS BW4A00E57.
       IDENTIFICATION DIVISION.
       CLASS-ID. CW4A00E57 INHERITS FROM AW4A00E57 BW4A00E57.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS AW4A00E57
           CLASS BW4A00E57
           PROPERTY PA.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. GO-UP.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01  R PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE AW4A00E57 OF SUPER "SHOW".
<<         MOVE SUPER :: "GV" TO R.
           DISPLAY R.
           MOVE PA OF AW4A00E57 OF SUPER TO R.
           DISPLAY R.
       END METHOD GO-UP.
       END OBJECT.
       END CLASS CW4A00E57.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W4A00E57.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CW4A00E57.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE CW4A00E57.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE CW4A00E57 "NEW" RETURNING O
           INVOKE O "GO-UP"
           STOP RUN.
       END PROGRAM W4A00E57.
