      *>--- conformance-case
      *> id: pb7913-override-fixed-table-of-variable-elements
      *> rules: [GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-p3]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7913. §2023:9.3.8.2.3 (§2014:9.3.8.1.2 p3):
      *>   "Variable-length groups conform if they are compatible
      *>   groups, and all variable-length data items correspond to
      *>   variable-length data items".
      *> E is OCCURS DYNAMIC in the superclass and OCCURS 2 in the
      *>   override, with the same element. The groups are compatible:
      *>   OCCURS 2 "is treated as though it were a dynamic-capacity
      *>   table" (§2023:8.5.1.12.3, §2014:8.5.1.9.2). But a table is a
      *>   variable-length data item only when it is a dynamic-capacity
      *>   one (§2023:8.5.1.11.1), whatever its elements hold, so the
      *>   superclass's E corresponds to none and the two do not
      *>   conform (§2023:11.7.3 SR9, §2014:11.7.2 SR9): COBOL0829.
      *> Control: pb7913_variable_elements_between_interfaces.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB13FB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 E OCCURS DYNAMIC FROM 1.
             10 F PIC X.
             10 S PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE G.
           MOVE "s" TO S(1).
       END METHOD TAKE.
       END OBJECT.
       END CLASS PB13FB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB13FS INHERITS PB13FB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB13FB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. TAKE OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 E OCCURS 2.
             10 F PIC X.
             10 S PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION USING BY REFERENCE G.
           MOVE "s" TO S(1).
       END METHOD TAKE.
       END OBJECT.
       END CLASS PB13FS.
