      *>--- conformance-case
      *> id: same_as_group_without_an_object_in_the_file
      *> rules: [SR-13.18.49.3-6, 2014-SR-13.18.49.2-6,
      *>    2002-SR-13.16.47.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR6: "When the SAME AS clause is specified in
      *> the file section, the description of data-name-1, including
      *> its subordinate data items, shall not contain a data item
      *> described with a USAGE OBJECT REFERENCE clause."
      *> The control of l1c27-same-as-file-objref-group: the same
      *> program with the violation removed (the group that data-name-1
      *> names holds no object reference).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C072.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "C5C072.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 FR SAME AS OGI.
       WORKING-STORAGE SECTION.
       01 OG TYPEDEF STRONG.
          05 OG-K PIC X.
          05 OG-R PIC X.
       01 OGI TYPE OG.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
