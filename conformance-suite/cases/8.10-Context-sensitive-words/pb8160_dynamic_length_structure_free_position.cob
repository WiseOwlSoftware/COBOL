      *>--- conformance-case
      *> id: pb8160_dynamic_length_structure_free_position
      *> rules: [SR-8.10-T3.22, 2014-SR-8.10-T1.69, 2014-GR-8.10-p1,
      *>    GR-8.10-p1]
      *> accept: {from: 2014}
      *> requires: [A.4.5]
      *> source-format: fixed
      *>---
      *> kb/Work PB8160 - the control: after the keyword STRUCTURE the
      *> clause prints the name, so the second STRUCTURE is the name,
      *> and the DYNAMIC LENGTH clause of a data item refers to it.
      *> §2002:8.10, §2014:8.10, §2023:8.10: "If a context-sensitive
      *> word is used where the context-sensitive word is permitted in
      *> the general format, the word is treated as a keyword;
      *> otherwise it is treated as a user-defined word".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8160X.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DYNAMIC LENGTH STRUCTURE STRUCTURE IS PREFIXED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D-1 PIC X DYNAMIC LENGTH STRUCTURE.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO D-1
           DISPLAY "[" D-1 "]"
           STOP RUN.
