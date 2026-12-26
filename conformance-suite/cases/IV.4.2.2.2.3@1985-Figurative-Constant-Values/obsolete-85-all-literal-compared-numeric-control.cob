      *>--- conformance-case
      *> id: obsolete-85-all-literal-compared-numeric-control
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-all-literal-compared-numeric. The
      *> literal of the marked statement has one character, so its ALL
      *> literal is no obsolete element; 1111 is not equal to N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9(4) VALUE 1212.
       PROCEDURE DIVISION.
       MAIN-P.
<<         IF N = ALL "1" DISPLAY "EQ" ELSE DISPLAY "NE".
           STOP RUN.
