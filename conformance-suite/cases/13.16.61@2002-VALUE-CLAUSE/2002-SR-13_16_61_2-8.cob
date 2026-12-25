      *>--- conformance-case
      *> id: 2002-SR-13_16_61_2-8
      *> rules: [2002-SR-13.16.61.2-8, 2014-SR-13.18.63.2-8]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:13.16.61.2 SR8 and §2014:13.18.63.2 SR8: "Editing
      *> characters in a picture character-string are included in
      *> determining the size of the data item, but do not cause editing
      *> of the initial value when the data item is initialized."
      *> ZZ9 VALUE "007" is 007: a compiler that edits it shows two
      *> spaces and 7. XBX VALUE "ABC" is ABC, not A, space, B.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. EDVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NE-ITEM  PIC ZZ9 VALUE "007".
       01  AE-ITEM  PIC XBX VALUE "ABC".
       PROCEDURE DIVISION.
           DISPLAY NE-ITEM
           DISPLAY AE-ITEM
           STOP RUN.
