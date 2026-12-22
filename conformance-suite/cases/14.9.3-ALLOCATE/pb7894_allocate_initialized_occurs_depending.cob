      *>--- conformance-case
      *> id: pb7894_allocate_initialized_occurs_depending
      *> rules: [GR-14.9.3.4-7, GR-14.9.20.4-8, GR-13.18.38.4-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7894. ALLOCATE INITIALIZED with a table whose
      *> DEPENDING item is outside the record.
      *> §2023:14.9.3.4 GR7: the storage "is initialized as if an
      *> INITIALIZE data-name-1 WITH FILLER ALL TO VALUE THEN TO
      *> DEFAULT statement were executed". §2023:14.9.20.4 GR8 gives
      *> the number of occurrences to the OCCURS clause, and
      *> §2023:13.18.38.4 GR8 a) uses "only that part of the table area
      *> that is specified by the value of the data item referenced by
      *> data-name-1 at the start of the operation".
      *> DERIVATION: N is 2, so occurrences 1 and 2 take their VALUE.
      *> Nothing gives a content to occurrence 3, so the case does not
      *> read it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7894A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N PIC 9 VALUE 2.
       01 P USAGE POINTER.
       01 R BASED.
          05 H PIC X(2) VALUE "HH".
          05 T PIC X(2) OCCURS 1 TO 5 DEPENDING ON N VALUE "AB".
       PROCEDURE DIVISION.
       MAIN-PARA.
           ALLOCATE R INITIALIZED RETURNING P
           DISPLAY "[" R "]"
           DISPLAY "[" H "][" T (1) "][" T (2) "]"
           FREE P
           STOP RUN.
