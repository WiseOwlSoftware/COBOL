      *>--- conformance-case
      *> id: 2002-GR-9_3_7_1_2-8-2-control
      *> rules: [2002-GR-9.3.7.1.2-8, 2014-GR-9.3.8.1.2-8,
      *>    GR-9.3.8.2.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-9_3_7_1_2-8-2: the same program without
      *> the violation.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. IK.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE P.
       END METHOD SHOW.
       END INTERFACE IK.
       IDENTIFICATION DIVISION.
       CLASS-ID. CK INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE IK.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS IK.
       PROCEDURE DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(5).
       PROCEDURE DIVISION USING BY REFERENCE P.
           DISPLAY "SHOW CALLED"
           GOBACK.
       END METHOD SHOW.
       END OBJECT.
       END CLASS CK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINPK.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CK
           INTERFACE IK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE IK.
       01 W PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
           INVOKE CK "NEW" RETURNING O
           INVOKE O "SHOW" USING BY REFERENCE W
           DISPLAY "OK"
           STOP RUN.
       END PROGRAM MAINPK.
