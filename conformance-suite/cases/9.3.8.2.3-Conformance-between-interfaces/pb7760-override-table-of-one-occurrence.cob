      *>--- conformance-case
      *> id: pb7760-override-table-of-one-occurrence
      *> rules: [GR-9.3.8.2.3-p4,
      *>    GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-p3, GR-9.3.5.3-7,
      *>    2014-GR-9.3.5.2-7, 2014-SR-11.7.2-9]
      *> source-format: fixed
      *>---
      *> kb/Work PB7760. §2023:9.3.8.2.3 (§2014:9.3.8.1.2 p3):
      *>   "Variable-length groups conform if they are compatible
      *>   groups, and all variable-length data items correspond to
      *>   variable-length data items".
      *> The superclass's table T is a dynamic-capacity table and the
      *>   override's has the fixed OCCURS 1. The groups are compatible
      *>   ("that table is treated as though it were a dynamic-capacity
      *>   table", §2023:8.5.1.12.3), but OCCURS 1 is no variable-length
      *>   data item (§2023:8.5.1.11.1), so they do not conform and
      *>   §2023:11.7.3 SR9 is violated: COBOL0829.
      *> Control: pb7760_variable_length_group_lengths, where every
      *>   dynamic-capacity table is opposite one.
       IDENTIFICATION DIVISION.
       CLASS-ID. PB60NB INHERITS BASE.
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
          05 T PIC X(2) OCCURS DYNAMIC FROM 1.
       PROCEDURE DIVISION USING BY REFERENCE G.
           MOVE "s" TO S.
       END METHOD M1.
       END OBJECT.
       END CLASS PB60NB.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB60NS INHERITS PB60NB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB60NB.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1 OVERRIDE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(2) OCCURS 1.
       PROCEDURE DIVISION USING BY REFERENCE G.
           MOVE "s" TO S.
       END METHOD M1.
       END OBJECT.
       END CLASS PB60NS.
