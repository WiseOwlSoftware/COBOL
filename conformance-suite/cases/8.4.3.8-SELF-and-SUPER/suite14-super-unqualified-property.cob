      *>--- conformance-case
      *> id: suite14-super-unqualified-property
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
      *> the marked object property names none of the two classes.
       IDENTIFICATION DIVISION.
       CLASS-ID. AW944BDBE INHERITS FROM BASE.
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
       END CLASS AW944BDBE.
       IDENTIFICATION DIVISION.
       CLASS-ID. BW944BDBE.
       END CLASS BW944BDBE.
       IDENTIFICATION DIVISION.
       CLASS-ID. CW944BDBE INHERITS FROM AW944BDBE BW944BDBE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS AW944BDBE
           CLASS BW944BDBE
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
           INVOKE AW944BDBE OF SUPER "SHOW".
           MOVE AW944BDBE OF SUPER :: "GV" TO R.
           DISPLAY R.
<<         MOVE PA OF SUPER TO R.
           DISPLAY R.
       END METHOD GO-UP.
       END OBJECT.
       END CLASS CW944BDBE.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W944BDBE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CW944BDBE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE CW944BDBE.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE CW944BDBE "NEW" RETURNING O
           INVOKE O "GO-UP"
           STOP RUN.
       END PROGRAM W944BDBE.
