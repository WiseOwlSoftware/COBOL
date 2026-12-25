      *>--- conformance-case
      *> id: dynamic-tables-in-eight-dimensions
      *> rules: [SR-8.5.1.9.1-3, 2014-SR-8.5.1.6.3-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: dynamic_tables_in_seven_dimensions
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.9.1 (§2014:8.5.1.6.3), item 3: a dynamic-capacity
      *> table "may be nested in any combination to the same number of
      *> levels as a fixed-capacity table", which is seven
      *> (§2023:13.18.38.3 SR10). D8 is the eighth dimension; four of
      *> the eight are fixed.
      *> A compiler that counts only the fixed-capacity tables fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNEIGHT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  D1 OCCURS 2 TIMES.
             03  D2 OCCURS DYNAMIC FROM 1 INITIALIZED.
               04  D3 OCCURS 2 TIMES.
                 05  D4 OCCURS DYNAMIC FROM 1 INITIALIZED.
                   06  D5 OCCURS 2 TIMES.
                     07  D6 OCCURS DYNAMIC FROM 1 INITIALIZED.
                       08  D7 OCCURS 2 TIMES.
<<                       09  D8 PIC X OCCURS DYNAMIC FROM 1.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "TRANSLATED"
           STOP RUN.
