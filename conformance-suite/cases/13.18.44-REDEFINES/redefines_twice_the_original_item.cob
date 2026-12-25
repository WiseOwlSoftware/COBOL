      *>--- conformance-case
      *> id: redefines_twice_the_original_item
      *> rules: [SR-13.18.44.3-7, 2014-SR-13.18.44.2-7,
      *>    2002-SR-13.16.42.2-8]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §2023:13.18.44.3 SR7: "Multiple redefinitions of the same
      *> storage area shall each specify as data-name-2 the data-name
      *> of the entry that originally defined the area."
      *> The control of pb93-redefines-of-redefinition: the same
      *> program with the violation removed (both redefinitions name
      *> the item that defined the area).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C045.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC.
           05 A PIC X(2) VALUE "ab".
           05 B REDEFINES A PIC X(2).
           05 C REDEFINES A PIC X(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY C.
           STOP RUN.
