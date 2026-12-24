      *>--- conformance-case
      *> id: pb7913_variable_elements_between_interfaces
      *> rules: [GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-p3]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7913. §2023:9.3.8.2.3 (§2014:9.3.8.1.2 p3):
      *>   "Variable-length groups conform if they are compatible
      *>   groups, and all variable-length data items correspond to
      *>   variable-length data items".
      *> The control of pb7913-override-fixed-table-of-variable-elements
      *>   and pb7913-implements-returning-odo-variable-elements.
      *> TAKE has E OCCURS 2 in the superclass and the same four items
      *>   written out in the override: the dynamic-length items are at
      *>   relative byte positions 1 and 2 in both, so each corresponds
      *>   to one (§2023:8.5.1.12.2). The override changes the argument
      *>   itself (§2023:14.2.3 GR8).
      *> GIVE has a dynamic-capacity E with that element in both the
      *>   interface and the class.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB13CI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 N PIC 9.
          05 E OCCURS DYNAMIC FROM 1.
             10 F PIC X.
             10 S PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION RETURNING R.
       END METHOD GIVE.
       END INTERFACE PB13CI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB13CB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB13CI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB13CI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 E OCCURS 2.
             10 F PIC X.
             10 S PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE G.
           DISPLAY "BASE " F(1) S(1) "/" F(2) S(2).
           MOVE "base" TO S(2).
       END METHOD TAKE.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 N PIC 9.
          05 E OCCURS DYNAMIC FROM 1.
             10 F PIC X.
             10 S PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION RETURNING R.
           MOVE 2 TO N.
           MOVE "x" TO F(1).
           MOVE "one" TO S(1).
           MOVE "y" TO F(2).
           MOVE "second" TO S(2).
       END METHOD GIVE.
       END OBJECT.
       END CLASS PB13CB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB13CS INHERITS PB13CB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB13CB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 F1 PIC X.
          05 S1 PIC X DYNAMIC LENGTH.
          05 F2 PIC X.
          05 S2 PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE G.
           DISPLAY "OVER " F1 S1 "/" F2 S2.
           MOVE "override" TO S2.
       END METHOD TAKE.
       END OBJECT.
       END CLASS PB13CS.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913I.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB13CB
           CLASS PB13CS
           INTERFACE PB13CI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB13CB.
       01 I USAGE OBJECT REFERENCE PB13CI.
       01 A.
          05 E OCCURS 2.
             10 F PIC X.
             10 S PIC X DYNAMIC LENGTH.
       01 D.
          05 N PIC 9.
          05 E OCCURS DYNAMIC FROM 1.
             10 F PIC X.
             10 S PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           MOVE "a" TO F OF A(1).
           MOVE "dyn" TO S OF A(1).
           MOVE "b" TO F OF A(2).
           MOVE "length" TO S OF A(2).
           INVOKE PB13CB "NEW" RETURNING O.
           INVOKE O "TAKE" USING A.
           DISPLAY F OF A(1) S OF A(1) "/" F OF A(2) S OF A(2).
           INVOKE PB13CS "NEW" RETURNING O.
           INVOKE O "TAKE" USING A.
           DISPLAY F OF A(1) S OF A(1) "/" F OF A(2) S OF A(2).
           SET I TO O.
           INVOKE I "GIVE" RETURNING D.
           DISPLAY N OF D F OF D(1) S OF D(1) "/" F OF D(2) S OF D(2).
           STOP RUN.
       END PROGRAM PB7913I.
