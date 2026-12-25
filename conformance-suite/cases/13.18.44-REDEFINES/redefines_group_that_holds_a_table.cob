      *>--- conformance-case
      *> id: redefines_group_that_holds_a_table
      *> rules: [SR-13.18.44.3-5, 2014-SR-13.18.44.2-5,
      *>    2002-SR-13.16.42.2-6]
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
      *> The control of pb177-redefines-target-occurs: the same program
      *> with the violation removed (the item after the table has no
      *> REDEFINES clause).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C040.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A.
           05 T PIC X(3) OCCURS 4.
           05 R PIC X(3).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "X"
           STOP RUN.
