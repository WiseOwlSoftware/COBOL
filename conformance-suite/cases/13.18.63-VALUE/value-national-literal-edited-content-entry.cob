      *>--- conformance-case
      *> id: value-national-literal-edited-content-entry
      *> rules: [SR-13.18.63.3-7, 2014-SR-13.18.63.2-4]
      *> flag: {kind: syntax, at: {from: 2014}, conflict: "the
      *>    item, of class alphanumeric, and its national literal"}
      *> control: value-literal-fits-content-entry-ok
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR7: "If the item is of category
      *> numeric-edited and the literal is of class alphanumeric or
      *> national, the class of the literal shall conform to that of
      *> the data item". At 2014 the item is of class alphanumeric, and
      *> §2014:13.18.63.2 SR4 asks for alphanumeric literals. The item
      *> has USAGE DISPLAY, the literal is national. The rule is one of
      *> all formats.
      *> Here format 5.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A10VD3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  U1 PIC S9.
           88  VALUE +5 VALID.
       01  U2 PIC N(3).
           88  VALUE N"ABC" VALID.
<<     01  U3 PIC ZZ9 USAGE DISPLAY.
<<         88  VALUE N"  1" VALID.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE".
           STOP RUN.
