      *>--- conformance-case
      *> id: usage_group_holding_program_pointer_searched
      *> rules: [2002-SR-13.16.58.2-7, 2014-SR-13.18.60.2-8,
      *>    SR-13.18.60.3-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR7: "A program-pointer data item may be
      *> referenced explicitly only in a CALL statement, an INITIALIZE
      *> statement, an INVOKE statement, a SET statement, a relation
      *> condition, a procedure division header, the argument list of
      *> an inline invocation of a method, and as an argument in a
      *> function-identifier."
      *> The control of usage-program-pointer-table-searched: the same
      *> program with the violation removed (the table searched is the
      *> group that holds the pointer).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C210.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GT IS TYPEDEF STRONG.
           05 PE OCCURS 3 TIMES INDEXED BY I.
           10 PT USAGE PROGRAM-POINTER.
       01 G TYPE GT.
       01 Q USAGE PROGRAM-POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET I TO 1
           SEARCH PE
               WHEN PT OF G (I) = Q
                   CONTINUE
           END-SEARCH
           DISPLAY "DONE"
           STOP RUN.
