      *>--- conformance-case
      *> id: l1c27-same-as-file-objref-elementary
      *> rules: [SR-13.18.49.3-6, 2014-SR-13.18.49.2-6,
      *>    2002-SR-13.16.47.2-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: same_as_no_object_in_the_file_section
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.49.3 SR6 — file-section SAME AS an OBJECT REFERENCE
      *> item
      *> "When the SAME AS clause is specified in the file section, the
      *> description of data-name-1, including its subordinate data
      *> items, shall not contain a data item described with a USAGE
      *> OBJECT REFERENCE clause."
      *> cite.py --check 13.18.49.3 "When the SAME AS clause is
      *>   specified in the file section, the description of
      *>   data-name-1, including its subordinate data items, shall not
      *>   contain a data item described with a USAGE OBJECT REFERENCE
      *>   clause" -> OK §2023:13.18.49.3 SR6
      *> THE ELEMENTARY ARM: data-name-1 OREF is itself the OBJECT
      *> REFERENCE item, a level-1 working-storage item (legal there;
      *> SR7 holds). The arm where the object reference is SUBORDINATE
      *> to data-name-1 is l1c27-same-as-file-objref-group. With FR
      *> described as PIC X, the program compiles clean. SAME AS is new
      *> in COBOL 2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C27J.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "L1C27J.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
<<     01 FR SAME AS OREF.
       WORKING-STORAGE SECTION.
       01 OREF USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
