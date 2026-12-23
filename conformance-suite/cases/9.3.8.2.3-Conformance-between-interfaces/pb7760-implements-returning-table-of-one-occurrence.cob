      *>--- conformance-case
      *> id: pb7760-implements-returning-table-of-one-occurrence
      *> rules: [GR-9.3.8.2.3-p4,
      *>    GR-9.3.8.2.3-9, 2014-GR-9.3.8.1.2-p3, 2014-SR-11.7.2-9,
      *>    2014-SR-11.8.2-2]
      *> source-format: fixed
      *>---
      *> kb/Work PB7760. §2023:9.3.8.2.3 (§2014:9.3.8.1.2 p3):
      *>   "Variable-length groups conform if they are compatible
      *>   groups, and all variable-length data items correspond to
      *>   variable-length data items".
      *> The returning items: the interface's T has the fixed OCCURS 1
      *>   and the class's is a dynamic-capacity table, which
      *>   corresponds to no variable-length data item. The class does
      *>   not conform to the interface it implements: COBOL0841.
      *> Control: pb7760_variable_length_group_lengths, where every
      *>   dynamic-capacity table is opposite one.
       IDENTIFICATION DIVISION.
       INTERFACE-ID. PB60RI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(2) OCCURS 1.
       PROCEDURE DIVISION RETURNING G.
       END METHOD M1.
       END INTERFACE PB60RI.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB60RC INHERITS BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           INTERFACE PB60RI.
       IDENTIFICATION DIVISION.
       OBJECT. IMPLEMENTS PB60RI.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LINKAGE SECTION.
       01 G.
          05 S PIC X DYNAMIC LENGTH.
          05 T PIC X(2) OCCURS DYNAMIC FROM 1.
       PROCEDURE DIVISION RETURNING G.
           MOVE "s" TO S.
       END METHOD M1.
       END OBJECT.
       END CLASS PB60RC.
