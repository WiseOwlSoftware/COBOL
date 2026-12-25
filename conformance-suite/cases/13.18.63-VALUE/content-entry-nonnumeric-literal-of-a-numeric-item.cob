      *>--- conformance-case
      *> id: content-entry-nonnumeric-literal-of-a-numeric-item
      *> rules: [SR-13.18.63.3-2, 2014-SR-13.18.63.2-2,
      *>    2002-SR-13.16.61.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: content-entry-literals-of-the-category-of-the-item
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR2 (§2014:13.18.63.2 SR2, §2002:13.16.61.2
      *> SR2), for all formats: "If the category of the subject of the
      *> entry is numeric, all literals in the VALUE clause shall be
      *> numeric". The marked entry has the format of a content
      *> validation. Fails if the literals of a data item and of a
      *> condition-name alone are compared with the category.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CEVNUM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U PIC 9.
<<         88  VALUE "A" VALID.
       01  X PIC X(2).
           88  VALUE "12" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
