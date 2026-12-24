      *>--- conformance-case
      *> id: suite14-super-unqualified-invoke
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
      *> the marked INVOKE statement names none of the two classes.
       IDENTIFICATION DIVISION.
       CLASS-ID. AWEF102E6 INHERITS FROM BASE.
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
       END CLASS AWEF102E6.
       IDENTIFICATION DIVISION.
       CLASS-ID. BWEF102E6.
       END CLASS BWEF102E6.
       IDENTIFICATION DIVISION.
       CLASS-ID. CWEF102E6 INHERITS FROM AWEF102E6 BWEF102E6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS AWEF102E6
           CLASS BWEF102E6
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
<<         INVOKE SUPER "SHOW".
           MOVE AWEF102E6 OF SUPER :: "GV" TO R.
           DISPLAY R.
           MOVE PA OF AWEF102E6 OF SUPER TO R.
           DISPLAY R.
       END METHOD GO-UP.
       END OBJECT.
       END CLASS CWEF102E6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WEF102E6.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CWEF102E6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE CWEF102E6.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE CWEF102E6 "NEW" RETURNING O
           INVOKE O "GO-UP"
           STOP RUN.
       END PROGRAM WEF102E6.
