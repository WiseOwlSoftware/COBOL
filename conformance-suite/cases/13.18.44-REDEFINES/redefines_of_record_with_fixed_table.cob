      *>--- conformance-case
      *> id: redefines_of_record_with_fixed_table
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
      *> The control of redefines-of-record-with-odo: the same program
      *> with the violation removed (the table of the redefined record
      *> has a fixed number of occurrences).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C064.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  A.
           05  T PIC X OCCURS 4 TIMES.
       01  B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
