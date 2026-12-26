      *>--- conformance-case
      *> id: pb7817-returning-kind-needs-override-2002
      *> rules: [2002-SR-11.6.2-4]
      *> flag: {kind: syntax, at: [2002]}
      *> control: pb7817-returning-kind-with-override-2002
      *> source-format: fixed
      *>---
      *> kb/Work PB7817 - §2002:11.6.2 SR4 a): "if this method
      *> definition is contained in a class definition, no inherited
      *> method shall have the same name as the method declared by this
      *> method definition", when the OVERRIDE phrase is not specified.
      *> COBOL 2002 has no method resolution signature. The two methods
      *> RX have no parameters, and their returning items differ in
      *> kind: a PIC X(4) item and a group of four characters, which
      *> 2014 takes for two signatures
      *> (pb7817_redefinition_by_returning_kind). The control has
      *> OVERRIDE.
      *> Fails if the signatures are compared and the class is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T7817MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T7817A
           CLASS T7817B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4).
       01  GR.
           05  GR1 PIC X(4).
       01  O USAGE OBJECT REFERENCE T7817A.
       01  U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
           INVOKE T7817A "NEW" RETURNING O
           INVOKE O "RX" RETURNING EL
           DISPLAY EL
           INVOKE O "RX" RETURNING GR
           DISPLAY GR
           INVOKE T7817B "NEW" RETURNING O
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
       END PROGRAM T7817MN.
       IDENTIFICATION DIVISION.
       CLASS-ID. T7817A INHERITS BASE.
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
       END CLASS T7817A.
       IDENTIFICATION DIVISION.
       CLASS-ID. T7817B INHERITS T7817A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS T7817A.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
<<     METHOD-ID. RX.
       DATA DIVISION.
       LINKAGE SECTION.
       01  R.
           05  R1 PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "SUBG" TO R.
       END METHOD RX.
       END OBJECT.
       END CLASS T7817B.
