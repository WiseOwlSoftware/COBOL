      *>--- conformance-case
      *> id: pb7812_content_value_by_formal
      *> rules: [2014-GR-9.3.6-L2.3, GR-9.3.6-L2.3,
      *>    2014-GR-9.3.6-L2.4, GR-9.3.6-L2.4, 2014-GR-9.3.6-L4.3,
      *>    GR-9.3.6-L4.3, 2014-GR-9.3.6-p8, 2014-GR-9.3.6-p9]
      *> accept: {from: 2014}
      *> files: [pb7812_value_lib.cbl]
      *> build: ["pb7812_value_lib.cbl > V7812LIB", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7812 - the argument of an INVOKE passed by
      *> content is moved to the formal parameter of the method
      *> that is bound: "the conformance rules are the same as for
      *> a MOVE statement with the argument as the sending operand
      *> and the corresponding formal parameter as the receiving
      *> operand" (§2014:14.8.1.1 SR2). The library invokes M
      *> through a V7812G reference (group formal) and through a
      *> V7812E reference (PIC X(4) formal) with SN, PIC S99 SIGN
      *> IS TRAILING SEPARATE, value -42; the objects are of those
      *> classes and of subclasses this program declares, whose own
      *> M has the formal of the other kind, so each is the method
      *> inspected first.
      *> A MOVE to a group moves the characters of SN, "42-" and a
      *> space. A MOVE of a signed numeric item to an alphanumeric
      *> one does not move the operational sign: "42" and two
      *> spaces.
       IDENTIFICATION DIVISION.
       CLASS-ID. V7812D INHERITS V7812G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS V7812G.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "D-M[" P "]".
       END METHOD M.
       END OBJECT.
       END CLASS V7812D.
       IDENTIFICATION DIVISION.
       CLASS-ID. V7812F INHERITS V7812E.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS V7812E.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. M.
       DATA DIVISION.
       LINKAGE SECTION.
       01  P.
           05  P1 PIC X(4).
       PROCEDURE DIVISION USING P.
           DISPLAY "F-M[" P "]".
       END METHOD M.
       END OBJECT.
       END CLASS V7812F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. V7812MN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS V7812T
           CLASS V7812U
           CLASS V7812G
           CLASS V7812E
           CLASS V7812D
           CLASS V7812F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G USAGE OBJECT REFERENCE V7812G.
       01  E USAGE OBJECT REFERENCE V7812E.
       01  T USAGE OBJECT REFERENCE V7812T.
       01  U USAGE OBJECT REFERENCE V7812U.
       PROCEDURE DIVISION.
           INVOKE V7812T "NEW" RETURNING T
           INVOKE V7812U "NEW" RETURNING U
           INVOKE V7812G "NEW" RETURNING G
           INVOKE T "TYPED" USING G
           INVOKE V7812D "NEW" RETURNING G
           INVOKE T "TYPED" USING G
           INVOKE V7812E "NEW" RETURNING E
           INVOKE U "TYPED" USING E
           INVOKE V7812F "NEW" RETURNING E
           INVOKE U "TYPED" USING E
           STOP RUN.
       END PROGRAM V7812MN.
