      *>--- conformance-case
      *> id: validation-entry-of-a-type-declaration
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of validation-entry-of-a-strong-type-declaration:
      *> the type declaration has no STRONG phrase. The entry of the
      *> elementary item F2 names its value invalid, so E1 is "E".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALWEAK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T IS TYPEDEF.
<<         88  VALUE "AB" IS INVALID.
           05  F1 PIC X(2).
       01  E1 PIC X VALIDATE-STATUS "E" WHEN ERROR FOR F2.
       01  F2 PIC X.
           88  VALUE "A" IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO F2
           VALIDATE F2
           DISPLAY "[" E1 "]"
           STOP RUN.
