      *>--- conformance-case
      *> id: pb7817_redefinition_by_returning_kind
      *> rules: [2014-SR-11.7.2-4, SR-11.7.3-4,
      *>    2014-GR-9.3.6-L2.1, GR-9.3.6-L2.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> kb/Work PB7817 - S7817B declares RX without OVERRIDE. Its
      *> returning item is a group of 4 characters and that of the
      *> RX it inherits from S7817A a PIC X(4) item, so the two
      *> method resolution signatures differ (§2014:9.3.5.2 6),
      *> §2023:9.3.5.3 6)) and "no inherited method shall have the
      *> same method resolution signature as the method declared by
      *> this method definition" (§2014:11.7.2 SR4 a), §2023:11.7.3
      *> SR4 a)) holds.
      *> On an S7817A the statement runs its own method: SUPR
      *> twice. On an S7817B the class of the object has a method
      *> that is an exact match, because the statement has no
      *> parameter, whatever its returning item: SUBG through the
      *> S7817A reference and through the universal one.
      *> COBOL-2002 relates the two by name and refuses the class
      *> (pb7817-returning-kind-needs-override-2002).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S7817MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S7817A
           CLASS S7817B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4).
       01  GR.
           05  GR1 PIC X(4).
       01  O USAGE OBJECT REFERENCE S7817A.
       01  U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE S7817A "NEW" RETURNING O
           INVOKE O "RX" RETURNING EL
           DISPLAY EL
           INVOKE O "RX" RETURNING GR
           DISPLAY GR
           INVOKE S7817B "NEW" RETURNING O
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
       END PROGRAM S7817MN.
       IDENTIFICATION DIVISION.
       CLASS-ID. S7817A INHERITS BASE.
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
       END CLASS S7817A.
       IDENTIFICATION DIVISION.
       CLASS-ID. S7817B INHERITS S7817A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS S7817A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. RX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R.
           05  R1 PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "SUBG" TO R.
       END METHOD RX.
       END OBJECT.
       END CLASS S7817B.
