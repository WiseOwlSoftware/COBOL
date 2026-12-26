      *>--- conformance-case
      *> id: property_set_of_a_numeric_edited_item
      *> rules: [GR-13.18.42.4-2, 2014-GR-13.18.42.3-2,
      *>    2002-GR-13.16.40.3-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.42.4 GR2 (§2014:13.18.42.3 GR2, §2002:13.16.40.3
      *> GR2): the implicit SET method of a subject "of category
      *> alphanumeric-edited, national-edited, or numeric-edited" holds
      *> MOVE LS-data-name TO data-name(1:), which "prevents the
      *> editing rules from being reapplied to the data".
      *> E is numeric-edited, PIC ZZ9.99. The property gets the
      *> characters 001.50 from a group item, a move with no editing
      *> (§2023:8.4.3.9.4 GR2: the item passed to the method has the
      *> description of its parameter). The characters go to E and come
      *> back as they are.
      *> Fails if the SET method, or the GET method, has a plain MOVE:
      *> it takes the value 1.5 and edits it again, [  1.50].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7B3PRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS P7B3PRC
           PROPERTY E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  O USAGE OBJECT REFERENCE P7B3PRC.
       01  G.
           05  G-1 PIC X(6) VALUE "001.50".
       01  X6 PIC X(6).
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE P7B3PRC "NEW" RETURNING O
           MOVE G TO E OF O
           MOVE E OF O TO X6
           DISPLAY "[" X6 "]"
           STOP RUN.
       END PROGRAM P7B3PRP.
       IDENTIFICATION DIVISION.
       CLASS-ID. P7B3PRC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC ZZ9.99 PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS P7B3PRC.
