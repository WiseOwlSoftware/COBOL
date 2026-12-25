      *>--- conformance-case
      *> id: subscript-on-condition-name-of-no-table
      *> rules: [SR-8.4.2.3.3-2, 2014-SR-8.4.1.2.2-2,
      *>    2002-SR-8.4.1.2.2-2, 1985-SR-IV.4.3.8.2.3-1]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: subscript-on-condition-name-of-no-table-control
      *> source-format: fixed
      *>---
      *> §2023:8.4.2.3.3 SR2 (§2002:8.4.1.2.2 SR2, §2014:8.4.1.2.2 SR2,
      *> §1985:IV.4.3.8.2.3 SR1): "If a subscript is specified, the data
      *> description entry describing qualified-data-name-1 or the
      *> conditional variable associated with qualified-condition-name-1
      *> shall contain an OCCURS clause or shall be subordinate to a data
      *> description entry that contains an OCCURS clause." S1, the
      *> conditional variable of S1-ONE, has no OCCURS clause and is
      *> subordinate to none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SUBCNDNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S1 PIC 9 VALUE 1.
           88  S1-ONE VALUE 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         IF S1-ONE (1) DISPLAY "ONE".
           STOP RUN.
