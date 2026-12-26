      *>--- conformance-case
      *> id: pb9971_inline_invocation_among_the_arguments
      *> rules: [GR-9.3.6-L2.1, 2014-GR-9.3.6-L2.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:9.3.6 1): a method of the class of the object whose
      *> parameters are an exact match of the invocation is bound. The
      *> object is of class PB9971B, whose method M has two elementary
      *> parameters of four characters; the M of the class it inherits
      *> has a group as its second one.
      *> The first argument is an inline method invocation, which is
      *> resolved by its own object while M is being resolved: a
      *> resolution of M that this one ends finds no method, and the
      *> run ends in the INVOKE statement.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9971A INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. F.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X(4).
       PROCEDURE DIVISION RETURNING R.
           MOVE "ABCD" TO R.
       END METHOD F.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 G.
          05 G1 PIC X(4).
       PROCEDURE DIVISION USING A G.
           DISPLAY "INHERITED " A " " G.
       END METHOD M.
       END OBJECT.
       END CLASS PB9971A.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB9971B INHERITS PB9971A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB9971A.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01 A PIC X(4).
       01 G PIC X(4).
       PROCEDURE DIVISION USING A G.
           DISPLAY "OWN " A " " G.
       END METHOD M.
       END OBJECT.
       END CLASS PB9971B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB9971P.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB9971A
           CLASS PB9971B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB9971A.
       01 E PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION.
           INVOKE PB9971B "NEW" RETURNING O
           INVOKE O "M" USING O :: "F" E
           STOP RUN.
       END PROGRAM PB9971P.
