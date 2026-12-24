      *>--- conformance-case
      *> id: pb8490_property_of_another_group
      *> rules: [GR-13.18.42.4-1, GR-13.18.42.4-2, SR-12.3.8.3-6,
      *>    SR-12.3.8.3-9, SR-11.8.3-2]
      *> accept: {from: 2002}
      *> files: [pb8490_property_lib.cbl]
      *> build: ["pb8490_property_lib.cbl > P8490PRL", "{self}"]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB8490. 13.18.42.4 general rule 2: "If the SET phrase
      *> is not specified, the PROPERTY clause causes a method to be
      *> defined for the containing object", and general rule 1 the same
      *> for GET. 9.3.9: "The subclass has all the methods defined for
      *> the inherited class definition". The class and the interface
      *> are defined by another compilation group, so this program has
      *> their methods from the external repository alone (12.3.8.3
      *> syntax rules 6 and 9), and an accessor it activates or
      *> inherits is the one the PROPERTY clause defined.
      *> The values follow from the VALUE clauses and the arithmetic:
      *> -12.50 + 2.75 = -9.75; -3 * 4 = -12; 41 + 1 = 42; -6 - 1 = -7;
      *> 1.5 * 2 = 3; (7 + 1) * 2 = 16.
      *> Each line can fail: an accessor whose parameter crosses in one
      *> form in the class and in another in this program is no method
      *> of the class at all, so 01 to 12 would not run; 13 and 14 read
      *> the property through the interface the class implements and an
      *> object of a subclass defined here.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P8490PRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACCT AS "P8490-Account"
           CLASS P8490SUB
           INTERFACE HB AS "P8490-HasBalance"
           PROPERTY BAL
           PROPERTY CNT
           PROPERTY PCK
           PROPERTY SEP
           PROPERTY FLT
           PROPERTY NAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A OBJECT REFERENCE ACCT.
       01 S OBJECT REFERENCE P8490SUB.
       01 I OBJECT REFERENCE HB.
       01 B PIC S9(5)V99 SIGN LEADING SEPARATE.
       01 BE PIC -(5)9.99.
       01 C PIC S9(4) SIGN LEADING SEPARATE.
       01 F PIC 9.9.
       PROCEDURE DIVISION.
           INVOKE ACCT "New" RETURNING A
           MOVE BAL OF A TO BE
           DISPLAY "01 " BE
           ADD 2.75 TO BAL OF A
           MOVE BAL OF A TO BE
           DISPLAY "02 " BE
           MOVE CNT OF A TO C
           DISPLAY "03 " C
           MULTIPLY 4 BY CNT OF A
           MOVE CNT OF A TO C
           DISPLAY "04 " C
           MOVE PCK OF A TO C
           DISPLAY "05 " C
           ADD 1 TO PCK OF A
           MOVE PCK OF A TO C
           DISPLAY "06 " C
           MOVE SEP OF A TO C
           DISPLAY "07 " C
           SUBTRACT 1 FROM SEP OF A
           MOVE SEP OF A TO C
           DISPLAY "08 " C
           MOVE FLT OF A TO F
           DISPLAY "09 " F
           COMPUTE FLT OF A = FLT OF A * 2
           MOVE FLT OF A TO F
           DISPLAY "10 " F
           DISPLAY "11 " NAM OF A
           MOVE "NEW" TO NAM OF A
           DISPLAY "12 " NAM OF A "."
           SET I TO A
           MOVE BAL OF I TO BE
           DISPLAY "13 " BE
           INVOKE P8490SUB "New" RETURNING S
           MOVE 7 TO BAL OF S
           SET I TO S
           ADD 1 TO BAL OF I
           INVOKE S "TWICE" RETURNING B
           MOVE B TO BE
           DISPLAY "14 " BE
           STOP RUN.
       END PROGRAM P8490PRP.

       IDENTIFICATION DIVISION.
       CLASS-ID. P8490SUB INHERITS FROM ACCT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS ACCT AS "P8490-Account"
           PROPERTY BAL.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TWICE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC S9(5)V99 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION RETURNING R.
           COMPUTE R = BAL OF SELF * 2.
       END METHOD TWICE.
       END OBJECT.
       END CLASS P8490SUB.
