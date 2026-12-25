      *>--- conformance-case
      *> id: redefines_with_fixed_table_in_redefinition
      *> rules: [SR-13.18.44.3-5, 2014-SR-13.18.44.2-5,
      *>    2002-SR-13.16.42.2-6, 1985-SR-VI.5.10.3-5]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR5: "The data description entry for
      *> data-name-2 shall not contain an OCCURS clause. However,
      *> data-name-2 may be subordinate to an item whose data
      *> description entry contains an OCCURS clause. In this case, the
      *> reference to data-name-2 in the REDEFINES clause shall not be
      *> subscripted. Neither the original definition nor the
      *> redefinition shall include an occurs-depending table."
      *> The control of pb1281-redefines-odo-in-redefinition: the same
      *> program with the violation removed (the table of the
      *> redefinition has a fixed number of occurrences).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C042.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 G.
           05 A PIC X(6) VALUE "ABCDEF".
           05 B REDEFINES A.
           10 B-T PIC X OCCURS 6 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A.
           STOP RUN.
