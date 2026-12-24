      *>--- conformance-case
      *> id: suite14_dynamic_table_file_section_control
      *> rules: [2014-SR-8.5.1.6.3-3, SR-8.5.1.9.1-3]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> Control of suite14-dynamic-table-in-file-section.
      *> §2014:8.5.1.6.3 (§2023:8.5.1.9.1) item 3: the dynamic-capacity
      *> table is in the working-storage section, and the table of the
      *> file section has a fixed capacity.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W6FFC552.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "w14dt.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           02  FK PIC X.
           02  FE PIC X OCCURS 3 TIMES.
       WORKING-STORAGE SECTION.
       01  G.
           02  E PIC X OCCURS DYNAMIC CAPACITY IN C TO 9.
       01  C-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "Z" TO E (3)
           MOVE C TO C-E
           DISPLAY C-E
           STOP RUN.
