      *>--- conformance-case
      *> id: redefines-of-record-with-odo
      *> rules: [SR-13.18.44.3-5, 2014-SR-13.18.44.2-5,
      *>    2002-SR-13.16.42.2-6, 1985-SR-VI.5.10.3-5]
      *> flag: {kind: syntax, at: {from: 85}, conflict: "the OCCURS DEPENDING entry T and the entry B, which redefines the record that holds it"}
      *> control: redefines_of_record_with_fixed_table
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR5: "The data description entry for
      *> data-name-2 shall not contain an OCCURS clause. However,
      *> data-name-2 may be subordinate to an item whose data
      *> description entry contains an OCCURS clause. In this case, the
      *> reference to data-name-2 in the REDEFINES clause shall not be
      *> subscripted. Neither the original definition nor the
      *> redefinition shall include an occurs-depending table."
      *> The original definition A includes an occurs-depending table.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5R005.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  A.
<<         05  T PIC X OCCURS 1 TO 4 TIMES DEPENDING ON N.
<<     01  B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
