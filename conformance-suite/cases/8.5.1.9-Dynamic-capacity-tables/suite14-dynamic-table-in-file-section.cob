      *>--- conformance-case
      *> id: suite14-dynamic-table-in-file-section
      *> rules: [2014-SR-8.5.1.6.3-3, SR-8.5.1.9.1-3]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite14_dynamic_table_file_section_control
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2014:8.5.1.6.3 (§2023:8.5.1.9.1) item 3: a dynamic-capacity
      *> table "may be defined in any place, other than the file
      *> section, in which a fixed-capacity table may be defined". The
      *> marked table is in a record of the file section.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W60C46EA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "w14dt.dat".
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  FR.
           02  FK PIC X.
<<         02  FE PIC X OCCURS DYNAMIC TO 3.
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
