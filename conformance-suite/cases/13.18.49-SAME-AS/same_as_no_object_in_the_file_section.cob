      *>--- conformance-case
      *> id: same_as_no_object_in_the_file_section
      *> rules: [SR-13.18.49.3-6, 2014-SR-13.18.49.2-6,
      *>    2002-SR-13.16.47.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR6: "When the SAME AS clause is specified in
      *> the file section, the description of data-name-1, including
      *> its subordinate data items, shall not contain a data item
      *> described with a USAGE OBJECT REFERENCE clause."
      *> The control of l1c27-same-as-file-objref-elementary: the same
      *> program with the violation removed (data-name-1 is an
      *> alphanumeric item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C071.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C5C071.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR SAME AS OREF.
       WORKING-STORAGE SECTION.
       01 OREF PIC X(4).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
