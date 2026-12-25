      *>--- conformance-case
      *> id: obsolete-85-all-literal-value-edited-control
      *> rules: [1985-SR-IV.4.2.2.2.3-L3.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of obsolete-85-all-literal-value-edited. The
      *> literal of the marked entry has one character, so its ALL
      *> literal is no obsolete element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OBSELEM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC ZZ99 VALUE ALL "1".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY A.
           STOP RUN.
