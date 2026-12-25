      *>--- conformance-case
      *> id: content-entry-literals-of-the-category-of-the-item
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2,
      *>    SR-13.18.63.3-4, 2014-SR-13.18.63.2-4,
      *>    2002-SR-13.16.61.2-4]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of
      *> content-entry-nonnumeric-literal-of-a-numeric-item and of
      *> content-entry-numeric-literal-of-an-alphanumeric-item: each
      *> literal is of the category of its item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CEVOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U PIC 9.
           88  VALUE 1 VALID.
       01  X PIC X(2).
           88  VALUE "12" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
