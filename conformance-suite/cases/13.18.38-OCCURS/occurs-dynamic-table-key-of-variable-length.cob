      *>--- conformance-case
      *> id: occurs-dynamic-table-key-of-variable-length
      *> rules: [SR-13.18.38.3-9, 2014-SR-13.18.38.2-9]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-table-rules-kept
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR9, for a table of format 4: "Data-name-2
      *> shall not reference a variable-length group." K8 holds a
      *> dynamic-length elementary item, so it is one.
      *> Fails if the compiler asks this of a fixed table (format 1)
      *> only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCF4I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R8.
<<         05  T8 OCCURS DYNAMIC TO 3 ASCENDING K8.
               10  K8.
                   15  D8 PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
