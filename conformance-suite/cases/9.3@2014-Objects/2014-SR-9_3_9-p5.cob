      *>--- conformance-case
      *> id: 2014-SR-9_3_9-p5
      *> rules: [2014-SR-9.3.9-p5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:9.3.9 p5 (Objects). An output test: the program must
      *> translate and run at 2014 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by inventory-2014 r31 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       CLASS-ID. P1 INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ALFA PIC X(3) VALUE "fpa".
       PROCEDURE DIVISION.
       METHOD-ID. SHOWFP.
       PROCEDURE DIVISION.
           DISPLAY ALFA.
       END METHOD SHOWFP.
       END FACTORY.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ALFA PIC X(3) VALUE "opa".
       01 BETA1 PIC X(3) VALUE "opb".
       01 GAMA PIC X(3) VALUE "opg".
       01 P3 PIC X(3) VALUE "op3".
       PROCEDURE DIVISION.
       METHOD-ID. SHOWP.
       PROCEDURE DIVISION.
           DISPLAY ALFA BETA1 GAMA P3.
       END METHOD SHOWP.
       METHOD-ID. MTH.
       PROCEDURE DIVISION.
           DISPLAY "MTH-P1".
       END METHOD MTH.
       END OBJECT.
       END CLASS P1.
       CLASS-ID. P2 INHERITS P1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P1.
       FACTORY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SHOWFP PIC X(3) VALUE "fsd".
       PROCEDURE DIVISION.
       METHOD-ID. ALFA.
       PROCEDURE DIVISION.
           DISPLAY "FM-ALFA " SHOWFP.
       END METHOD ALFA.
       END FACTORY.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MTH PIC X(4) VALUE "dmth".
       01 SHOWP PIC X(4) VALUE "dshp".
       01 GAMA PIC X(3) VALUE "sg1" PROPERTY.
       PROCEDURE DIVISION.
       METHOD-ID. ALFA.
       PROCEDURE DIVISION.
           DISPLAY "M-ALFA " MTH " " SHOWP.
       END METHOD ALFA.
       METHOD-ID. BETA1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 ALFA PIC X(3) VALUE "loc".
       LINKAGE SECTION.
       01 P3 PIC X(3).
       PROCEDURE DIVISION USING P3.
           DISPLAY "M-BETA " ALFA P3.
       END METHOD BETA1.
       END OBJECT.
       END CLASS P2.
       CLASS-ID. P3 INHERITS P2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P2.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P1 PIC X(3) VALUE "dp1".
       01 BASE PIC X(3) VALUE "bas".
       PROCEDURE DIVISION.
       METHOD-ID. SH3.
       PROCEDURE DIVISION.
           DISPLAY P1 BASE.
       END METHOD SH3.
       END OBJECT.
       END CLASS P3.
       PROGRAM-ID. MAINP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P2
           CLASS P3
           PROPERTY GAMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K OBJECT REFERENCE P2.
       01 K3 OBJECT REFERENCE P3.
       01 A PIC XXX VALUE "arg".
       PROCEDURE DIVISION.
           INVOKE P2 "ALFA"
           INVOKE P2 "SHOWFP"
           INVOKE P3 "NEW" RETURNING K3
           SET K TO K3
           INVOKE K "ALFA"
           INVOKE K "BETA1" USING A
           INVOKE K "SHOWP"
           INVOKE K "MTH"
           INVOKE K3 "SH3"
           DISPLAY GAMA OF K
           STOP RUN.
       END PROGRAM MAINP.
