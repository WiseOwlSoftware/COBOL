      *>--- conformance-case
      *> id: usage_group_holding_data_pointer_searched
      *> rules: [2002-SR-13.16.58.2-8, 2014-SR-13.18.60.2-9,
      *>    SR-13.18.60.3-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR8: "A data-pointer data item may be
      *> referenced explicitly only in a CALL statement, an INITIALIZE
      *> statement, an INVOKE statement, a SET statement, a relation
      *> condition, a procedure division header, the argument list of
      *> an inline invocation of a method, as an argument in a
      *> function-identifier, in the RETURNING phrase of an ALLOCATE
      *> statement, or in a FREE statement."
      *> The control of usage-data-pointer-table-searched: the same
      *> program with the violation removed (the table searched is the
      *> group that holds the pointer).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C211.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GT IS TYPEDEF STRONG.
           05 PE OCCURS 3 TIMES INDEXED BY I.
           10 PT USAGE POINTER.
       01 G TYPE GT.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET I TO 1
           SEARCH PE
               WHEN PT OF G (I) = Q
                   CONTINUE
           END-SEARCH
           DISPLAY "DONE"
           STOP RUN.
