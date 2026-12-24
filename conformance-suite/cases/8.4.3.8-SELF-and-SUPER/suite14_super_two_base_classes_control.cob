      *>--- conformance-case
      *> id: suite14_super_two_base_classes_control
      *> rules: [2002-SR-8.4.2.8.2-5, 2014-SR-8.4.2.8.2-5,
      *>    SR-8.4.3.8.3-5]
      *> accept: {from: 2002}
      *> requires: [A.4.10]
      *> source-format: fixed
      *>---
      *> Control of the suite14-super tests. The class C inherits from
      *> two classes, and each SUPER of its method names the one it
      *> means (§2014:8.4.2.8.2 SR5, §2002:8.4.2.8.2 SR5,
      *> §2023:8.4.3.8.3 SR5). The property and the methods are those
      *> of the first of them.
       IDENTIFICATION DIVISION.
       CLASS-ID. AW6DE7847 INHERITS FROM BASE.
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
       END CLASS AW6DE7847.
       IDENTIFICATION DIVISION.
       CLASS-ID. BW6DE7847.
       END CLASS BW6DE7847.
       IDENTIFICATION DIVISION.
       CLASS-ID. CW6DE7847 INHERITS FROM AW6DE7847 BW6DE7847.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS AW6DE7847
           CLASS BW6DE7847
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
           INVOKE AW6DE7847 OF SUPER "SHOW".
           MOVE AW6DE7847 OF SUPER :: "GV" TO R.
           DISPLAY R.
           MOVE PA OF AW6DE7847 OF SUPER TO R.
           DISPLAY R.
       END METHOD GO-UP.
       END OBJECT.
       END CLASS CW6DE7847.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6DE7847.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CW6DE7847.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE CW6DE7847.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE CW6DE7847 "NEW" RETURNING O
           INVOKE O "GO-UP"
           STOP RUN.
       END PROGRAM W6DE7847.
