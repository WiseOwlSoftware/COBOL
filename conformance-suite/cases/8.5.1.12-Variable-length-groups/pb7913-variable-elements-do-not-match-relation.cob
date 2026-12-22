      *>--- conformance-case
      *> id: pb7913-variable-elements-do-not-match-relation
      *> rules: [GR-8.5.1.12.1-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7913. The refusal beside
      *> pb7913_fixed_table_of_variable_elements: T1 and T2 correspond,
      *> but their elements are two bytes and one byte long before the
      *> dynamic-length item, and §2023:8.5.1.12.3 (§2014:8.5.1.9.2)
      *> matches two tables "when the byte length of their elements is
      *> equal and their elements are compatible". So the groups are
      *> not compatible and §2023:8.5.1.12.1 (§2014:8.5.1.9) allows no
      *> comparison.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 T1 OCCURS 2.
             10 F1 PIC XX.
             10 D1 PIC X DYNAMIC LENGTH.
       01 G2.
          05 T2 OCCURS DYNAMIC CAPACITY IN C2.
             10 F2 PIC X.
             10 D2 PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
           IF G1 = G2 DISPLAY "NO" END-IF
           STOP RUN.
