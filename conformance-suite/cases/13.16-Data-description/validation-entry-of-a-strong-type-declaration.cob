      *>--- conformance-case
      *> id: validation-entry-of-a-strong-type-declaration
      *> rules: [SR-13.16.3-24, 2014-SR-13.16.2-24, 2002-SR-13.14.2-22]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: validation-entry-of-a-type-declaration
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> §2002:13.14.2 SR22 g) (§2014:13.16.2 SR24, §2023:13.16.3 SR24):
      *> a level 88 entry may not follow "A type declaration described
      *> with the STRONG phrase". The rule is one of format 3 and
      *> format 4; here the entry has the format 4, without a
      *> condition-name. A compiler that applies the rule to
      *> condition-names only accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. VALSTRD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T IS TYPEDEF STRONG.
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
