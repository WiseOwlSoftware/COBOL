      *>--- conformance-case
      *> id: pb7760-override-table-in-element
      *> rules: [GR-9.3.8.2.3-p4,
      *>    GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-p3]
      *> source-format: fixed
      *>---
      *> kb/Work PB7760. §2023:9.3.8.2.3 (§2014:9.3.8.1.2 p3):
      *>   "Variable-length groups conform if they are compatible
      *>   groups, and all variable-length data items correspond to
      *>   variable-length data items".
      *> E is a dynamic-capacity table in both groups, and its element
      *>   holds a dynamic-capacity table U in the superclass and one
      *>   of the fixed OCCURS 1 in the override: a variable-length
      *>   data item of the group that corresponds to none: COBOL0829.
      *> Control: pb7760_variable_length_group_lengths, where every
      *>   dynamic-capacity table is opposite one.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB60EB INHERITS BASE.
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
          05 E OCCURS DYNAMIC FROM 1.
             10 S PIC X DYNAMIC LENGTH.
             10 U PIC X OCCURS DYNAMIC FROM 1.
       PROCEDURE DIVISION USING BY REFERENCE G.
           MOVE "s" TO S(1).
       END METHOD M1.
       END OBJECT.
       END CLASS PB60EB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB60ES INHERITS PB60EB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB60EB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1 OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 E OCCURS DYNAMIC FROM 1.
             10 S PIC X DYNAMIC LENGTH.
             10 U PIC X OCCURS 1.
       PROCEDURE DIVISION USING BY REFERENCE G.
           MOVE "s" TO S(1).
       END METHOD M1.
       END OBJECT.
       END CLASS PB60ES.
