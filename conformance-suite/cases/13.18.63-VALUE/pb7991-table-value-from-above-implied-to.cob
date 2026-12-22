      *>--- conformance-case
      *> id: pb7991-table-value-from-above-implied-to
      *> rules: [SR-13.18.63.3-21, GR-13.18.63.4-14]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.63.4 GR14 (§2014:13.18.63.3 GR14): "If the TO
      *> phrase is not specified, it is as if the TO phrase were
      *> specified with each subscript-2 as ... in the case of a
      *> dynamic-capacity table, the expected number of occurrences",
      *> 4. SR21: subscript-2 shall be "the same occurrence or a
      *> successive occurrence of the table element associated with
      *> the corresponding subscript-1", and 4 precedes 6: COBOL1587.
      *> pb7991_table_value_above_expected_capacity is the control:
      *> FROM (6) TO (7) in the same table is legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7991B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 T PIC X OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 4
              INITIALIZED VALUE "a" FROM (6).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY T(1)
           STOP RUN.
       END PROGRAM P7991B.
