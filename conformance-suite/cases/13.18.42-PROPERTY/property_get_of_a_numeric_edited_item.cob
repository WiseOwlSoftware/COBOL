      *>--- conformance-case
      *> id: property_get_of_a_numeric_edited_item
      *> rules: [GR-13.18.42.4-1, 2014-GR-13.18.42.3-1,
      *>    2002-GR-13.16.40.3-1, SR-13.18.63.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.4 GR1, §2014:13.18.42.3 GR1,
      *> §2002:13.16.40.3 GR1: for a subject of category
      *> numeric-edited the implicit GET method holds "MOVE data-name
      *> TO LS-data-name (1:)", and by its NOTE this "prevents the
      *> editing rules from being reapplied to the data".
      *> The VALUE clause puts 001.50 into E as it stands, where the
      *> editing of 1.5 by ZZ9.99 gives two spaces for the zeros. So
      *> the property is 001.50. A GET method with a plain MOVE
      *> de-edits and edits again: [  1.50].
       IDENTIFICATION DIVISION.
       CLASS-ID. PGNUMEDC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZ9.99 VALUE "001.50" PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PGNUMEDC.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PGNUMED.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PGNUMEDC
           PROPERTY E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE PGNUMEDC.
       01  X6 PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PGNUMEDC "NEW" RETURNING O
           MOVE E OF O TO X6
           DISPLAY "[" X6 "]"
           STOP RUN.
       END PROGRAM PGNUMED.
