      *>--- conformance-case
      *> id: occurs-depending-table-key-with-a-subscript
      *> rules: [SR-13.18.38.3-2, 2014-SR-13.18.38.2-2,
      *>    SR-13.18.38.3-5, 2014-SR-13.18.38.2-5,
      *>    2002-SR-13.16.36.2-5, 1985-SR-VI.5.8.3-4]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: occurs-depending-table-rules-kept
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR5, for a table of format 2: "Data-name-2
      *> shall be specified without the subscripting normally
      *> required." The key is written K5 (1). SR2 says it too:
      *> "Data-name-1 and data-name-2 shall not be subscripted."
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF2F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 2.
       01  R5.
<<         05  T5 OCCURS 1 TO 3 DEPENDING N ASCENDING K5 (1).
               10  K5 PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
