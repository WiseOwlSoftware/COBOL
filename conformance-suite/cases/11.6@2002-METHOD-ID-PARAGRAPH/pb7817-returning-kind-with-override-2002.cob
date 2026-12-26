      *>--- conformance-case
      *> id: pb7817-returning-kind-with-override-2002
      *> rules: [2002-SR-11.6.2-3]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of pb7817-returning-kind-needs-override-2002.
      *> §2002:11.6.2 SR3: "If the OVERRIDE phrase is specified, there
      *> shall be a method with the same name as the method declared by
      *> this method definition defined in a superclass." Here it is
      *> specified, so the class is legal, and an object of the
      *> subclass runs the method of the subclass: SUBG.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. K7817MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K7817A
           CLASS K7817B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4).
       01  GR.
           05  GR1 PIC X(4).
       01  O USAGE OBJECT REFERENCE K7817A.
       01  U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE K7817A "NEW" RETURNING O
           INVOKE O "RX" RETURNING EL
           DISPLAY EL
           INVOKE O "RX" RETURNING GR
           DISPLAY GR
           INVOKE K7817B "NEW" RETURNING O
           INVOKE O "RX" RETURNING EL
           DISPLAY EL
           INVOKE O "RX" RETURNING GR
           DISPLAY GR
           SET U TO O
           INVOKE U "RX" RETURNING EL
           DISPLAY EL
           INVOKE U "RX" RETURNING GR
           DISPLAY GR
           STOP RUN.
       END PROGRAM K7817MN.
       IDENTIFICATION DIVISION.
       CLASS-ID. K7817A INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "SUPR" TO R.
       END METHOD RX.
       END OBJECT.
       END CLASS K7817A.
       IDENTIFICATION DIVISION.
       CLASS-ID. K7817B INHERITS K7817A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS K7817A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RX OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R.
           05  R1 PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "SUBG" TO R.
       END METHOD RX.
       END OBJECT.
       END CLASS K7817B.
