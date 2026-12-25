      *>--- conformance-case
      *> id: usage-data-pointer-table-searched
      *> rules: [2002-SR-13.16.58.2-8, 2014-SR-13.18.60.2-9,
      *>    SR-13.18.60.3-9]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage_group_holding_data_pointer_searched
      *> source-format: fixed
      *>---
      *> §2002:13.16.58.2 SR8: "A data-pointer data item may be
      *> referenced explicitly only in a CALL statement, an INITIALIZE
      *> statement, an INVOKE statement, a SET statement, a relation
      *> condition, a procedure division header, the argument list of
      *> an inline invocation of a method, as an argument in a
      *> function-identifier, in the RETURNING phrase of an ALLOCATE
      *> statement, or in a FREE statement."
      *> PT is a table of elementary data-pointer items and SEARCH PT
      *> references it explicitly (ISO 2023 8.4.5); the list of the rule
      *> does not name SEARCH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5XS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GT IS TYPEDEF STRONG.
           05 PT OCCURS 3 TIMES INDEXED BY I USAGE POINTER.
       01 G TYPE GT.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-P.
           SET I TO 1
<<         SEARCH PT
               WHEN PT OF G (I) = Q
                   CONTINUE
           END-SEARCH
           DISPLAY "DONE"
           STOP RUN.
