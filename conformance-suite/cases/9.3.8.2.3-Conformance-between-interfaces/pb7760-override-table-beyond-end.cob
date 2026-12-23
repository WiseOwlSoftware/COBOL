      *>--- conformance-case
      *> id: pb7760-override-table-beyond-end
      *> rules: [GR-9.3.8.2.3-p4,
      *>    GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-p3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7760. §2023:9.3.8.2.3 (§2014:9.3.8.1.2 p3):
      *>   "Variable-length groups conform if they are compatible
      *>   groups, and all variable-length data items correspond to
      *>   variable-length data items".
      *> The superclass's group ends with a dynamic-capacity table T
      *>   the override's group does not have. Beyond the shorter
      *>   group's last character it is "treated as if it corresponds to
      *>   a space-filled fixed-length table" (§2023:8.5.1.12.2), which
      *>   makes the groups compatible and is no variable-length data
      *>   item: COBOL0829.
      *> Control: pb7760_variable_length_group_lengths, where every
      *>   dynamic-capacity table is opposite one.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB60TB INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 A PIC X(3).
          05 T PIC X(2) OCCURS DYNAMIC FROM 1.
       PROCEDURE DIVISION USING BY REFERENCE G.
           MOVE "s" TO S.
       END METHOD M1.
       END OBJECT.
       END CLASS PB60TB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB60TS INHERITS PB60TB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB60TB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1 OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 A PIC X(3).
       PROCEDURE DIVISION USING BY REFERENCE G.
           MOVE "s" TO S.
       END METHOD M1.
       END OBJECT.
       END CLASS PB60TS.
