      *>--- conformance-case
      *> id: pb7269_group_formal_conforms
      *> rules: [GR-9.3.8.2.3-3, GR-9.3.8.2.3-6, GR-9.3.8.2.3-p3,
      *>    2014-GR-9.3.8.1.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:9.3.8.2.3 (§2002:9.3.7.1.2): "An alphanumeric group
      *>   item that is not strongly typed is, for the purpose of
      *>   conformance checking, considered to be equivalent to an
      *>   elementary alphanumeric data item of the same length."
      *> §2023:11.8.3 SR2: "Each method prototype in each implemented
      *>   interface shall be such that the object interface of this
      *>   class conforms to all implemented interfaces."
      *> Interface-2 = PB69CI (SHOW USING P PIC X(6) RETURNING R
      *>   PIC X(4)); interface-1 = the object interface of PB69CC,
      *>   which IMPLEMENTS PB69CI and describes P as a 3+3 group and R
      *>   as a 2+2 group. Each group is equivalent to the elementary
      *>   PIC X(6) / PIC X(4) item of its length, which has the same
      *>   clauses as the prototype's item (rules 3 and 6), so the class
      *>   conforms and the program translates and runs. Fails if the
      *>   group is compared clause by clause without the equivalence
      *>   (refused for lacking PICTURE), or if the run passes the wrong
      *>   storage: the method shows the argument's two halves, changes
      *>   it in place, and returns "OK!!".
      *> The equivalence is for conformance checking only. From
      *>   COBOL-2014 an argument by reference matches a parameter of
      *>   the object's method with the same PICTURE clause
      *>   (§2023:9.3.6, rule 3 e)), so W and RR are groups, as P and R
      *>   of PB69CC are. An elementary argument is
      *>   pb7812_interface_method_of_other_kind's.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB69CI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC X(6).
       01 R PIC X(4).
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
       END METHOD SHOW.
       END INTERFACE PB69CI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB69CC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB69CI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB69CI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. SHOW.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P.
          05 P1 PIC X(3).
          05 P2 PIC X(3).
       01 R.
          05 R1 PIC X(2).
          05 R2 PIC X(2).
       PROCEDURE DIVISION USING BY REFERENCE P RETURNING R.
           DISPLAY P1 "/" P2
           MOVE "XYZ123" TO P
           MOVE "OK" TO R1
           MOVE "!!" TO R2.
       END METHOD SHOW.
       END OBJECT.
       END CLASS PB69CC.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB69CM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB69CC
           INTERFACE PB69CI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE PB69CI.
       01 W.
          05 W1 PIC X(6) VALUE "ABCDEF".
       01 RR.
          05 RR1 PIC X(4).
       PROCEDURE DIVISION.
           INVOKE PB69CC "NEW" RETURNING OREF
           INVOKE OREF "SHOW" USING BY REFERENCE W RETURNING RR
           DISPLAY W
           DISPLAY RR
           STOP RUN.
       END PROGRAM PB69CM.
