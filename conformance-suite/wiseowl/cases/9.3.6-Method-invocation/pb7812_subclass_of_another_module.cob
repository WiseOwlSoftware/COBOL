      *>--- conformance-case
      *> id: pb7812_subclass_of_another_module
      *> rules: [2014-GR-9.3.6-L2.1, GR-9.3.6-L2.1,
      *>    2014-GR-9.3.6-L2.2, GR-9.3.6-L2.2, 2014-GR-9.3.6-L2.3,
      *>    GR-9.3.6-L2.3, 2014-GR-9.3.6-L2.4, GR-9.3.6-L2.4,
      *>    2014-GR-9.3.6-L4.3, GR-9.3.6-L4.3, 2014-GR-9.3.6-p8,
      *>    2014-GR-9.3.6-p9]
      *> accept: {from: 2014}
      *> files: [pb7812_subclass_lib.cbl]
      *> build: ["pb7812_subclass_lib.cbl > P7812LIB", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7812 - "It is the class of the actual object
      *> referenced at runtime that is used in resolving a method
      *> invocation" (§2023:9.3.6, §2014:9.3.6), whether or not the
      *> compilation of the INVOKE knew that class. The library
      *> defines P7812G, whose M has a group formal of 4 characters
      *> (G-M), and invokes M through a P7812G reference (P7812T),
      *> through SELF (SELFR, SELFC) and through SUPER (P7812H).
      *> This program defines, afterwards, P7812D, which inherits
      *> P7812G and declares its own M with a PIC X(4) formal (D-M)
      *> without OVERRIDE, and P7812GE, which inherits P7812G then
      *> P7812E (E-M, PIC X(4)).
      *> TYPED passes by content a PIC X(4) item, a group, a
      *> JUSTIFIED item and a literal, then a group by reference.
      *> On a P7812D the PIC X(4) item is an exact match of D-M;
      *> the group is "an exact match" in "each inherited class
      *> upward" only, G-M; the JUSTIFIED item matches both and
      *> neither exactly, so the class of the object is taken
      *> first, D-M; the literal is an item of the implied PICTURE
      *> X(4) (§2023:13.16.3 SR9), an exact match of D-M. On a
      *> P7812GE it is one of E-M, and the JUSTIFIED item binds G-M,
      *> the first class in the INHERITS order.
      *> SELF is resolved in the class of the object: by reference
      *> and by content EL binds the PIC X(4) method and GR the
      *> group's. SUPER searches from the superclass of the class
      *> that contains the statement, so P7812HD's own M is not
      *> inspected.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7812D INHERITS P7812G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7812G.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "D-M".
       END METHOD M.
       END OBJECT.
       END CLASS P7812D.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7812E INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "E-M".
       END METHOD M.
       END OBJECT.
       END CLASS P7812E.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7812GE INHERITS P7812G P7812E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7812G
           CLASS P7812E.
       END CLASS P7812GE.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7812HD INHERITS P7812H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7812H.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "HD-M".
       END METHOD M.
       END OBJECT.
       END CLASS P7812HD.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7812MAIN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7812T
           CLASS P7812G
           CLASS P7812H
           CLASS P7812D
           CLASS P7812GE
           CLASS P7812HD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  EL PIC X(4) VALUE "ELEM".
       01  GR.
           05  GR1 PIC X(4) VALUE "GRUP".
       01  G USAGE OBJECT REFERENCE P7812G.
       01  H USAGE OBJECT REFERENCE P7812H.
       01  T USAGE OBJECT REFERENCE P7812T.
       PROCEDURE DIVISION.
           INVOKE P7812T "NEW" RETURNING T
           INVOKE P7812G "NEW" RETURNING G
           DISPLAY "G"
           INVOKE T "TYPED" USING G
           INVOKE P7812D "NEW" RETURNING G
           DISPLAY "D"
           INVOKE T "TYPED" USING G
           INVOKE G "SELFR" USING EL GR
           INVOKE G "SELFC" USING EL GR
           INVOKE P7812GE "NEW" RETURNING G
           DISPLAY "GE"
           INVOKE T "TYPED" USING G
           INVOKE G "SELFR" USING EL GR
           INVOKE G "SELFC" USING EL GR
           INVOKE P7812HD "NEW" RETURNING H
           DISPLAY "HD"
           INVOKE H "VIASUPER" USING EL GR
           STOP RUN.
       END PROGRAM P7812MAIN.
