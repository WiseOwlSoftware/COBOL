      *>--- conformance-case
      *> id: pb7913-implements-returning-odo-variable-elements
      *> rules: [GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7913. §2023:9.3.8.2.3 (§2014:9.3.8.1.2 p3):
      *>   "Variable-length groups conform if they are compatible
      *>   groups, and all variable-length data items correspond to
      *>   variable-length data items".
      *> The interface's GIVE returns a dynamic-capacity table E, and
      *>   the class that implements it an OCCURS DEPENDING one with the
      *>   same element: compatible (§2023:8.5.1.12.3), but OCCURS
      *>   DEPENDING is no variable-length data item (§2023:8.5.1.11.1),
      *>   so the object does not conform to the interface it says it
      *>   implements: COBOL0841.
      *> Control: pb7913_variable_elements_between_interfaces.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB13OI.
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
       END INTERFACE PB13OI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB13OC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB13OI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB13OI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. GIVE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R.
          05 N PIC 9.
          05 E OCCURS 1 TO 3 DEPENDING ON N.
             10 F PIC X.
             10 S PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION RETURNING R.
           MOVE 1 TO N.
           MOVE "s" TO S(1).
       END METHOD GIVE.
       END OBJECT.
       END CLASS PB13OC.
