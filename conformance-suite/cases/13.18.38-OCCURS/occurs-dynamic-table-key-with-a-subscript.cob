      *>--- conformance-case
      *> id: occurs-dynamic-table-key-with-a-subscript
      *> rules: [SR-13.18.38.3-2, 2014-SR-13.18.38.2-2,
      *>    SR-13.18.38.3-5, 2014-SR-13.18.38.2-5]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-table-rules-kept
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR5, for a table of format 4: "Data-name-2
      *> shall be specified without the subscripting normally
      *> required." The key is written K5 (1). SR2 says it too:
      *> "Data-name-1 and data-name-2 shall not be subscripted."
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF4F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R5.
<<         05  T5 OCCURS DYNAMIC TO 3 ASCENDING K5 (1).
               10  K5 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
