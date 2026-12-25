      *>--- conformance-case
      *> id: dynamic_tables_in_seven_dimensions
      *> rules: [SR-8.5.1.9.1-3, 2014-SR-8.5.1.6.3-3, SR-8.5.1.9.2-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:8.5.1.9.1 item 3 (§2014:8.5.1.6.3): a dynamic-capacity
      *> table "may be nested in any combination to the same number of
      *> levels as a fixed-capacity table", and a table has at most
      *> seven dimensions (§2023:13.18.38.3, §2014:13.18.38.2).
      *> D2, D4 and D6 are dynamic-capacity tables, each within a
      *> fixed-capacity table and holding one. A store into occurrence
      *> 2 of each creates that occurrence; its other element has the
      *> initial value of the INITIALIZED phrase, as occurrence 1 has.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNSEVEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           02  D1 OCCURS 2 TIMES.
             03  D2 OCCURS DYNAMIC FROM 1 INITIALIZED.
               04  D3 OCCURS 2 TIMES.
                 05  D4 OCCURS DYNAMIC FROM 1 INITIALIZED.
                   06  D5 OCCURS 2 TIMES.
                     07  D6 OCCURS DYNAMIC FROM 1 INITIALIZED.
                       08  D7 PIC X VALUE "-" OCCURS 2 TIMES.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "S" TO D7 (2 2 2 2 2 2 2)
           DISPLAY D7 (2 2 2 2 2 2 1) D7 (2 2 2 2 2 2 2)
           MOVE "F" TO D7 (1 1 1 1 1 1 1)
           DISPLAY D7 (1 1 1 1 1 1 1) D7 (1 1 1 1 1 1 2)
           DISPLAY D7 (2 1 1 1 1 1 1) D7 (2 2 2 2 1 1 2)
           STOP RUN.
