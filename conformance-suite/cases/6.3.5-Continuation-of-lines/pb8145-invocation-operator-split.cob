      *>--- conformance-case
      *> id: pb8145-invocation-operator-split
      *> rules: [SR-6.3.5-2, 2002-SR-6.2.4-p7, 2014-SR-6.3.4-p7]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:6.3.5 SR2 (§2002:6.2.4; §2014:6.3.4): "All characters
      *> forming an invocation operator shall be specified on the same
      *> line." Its control is pb8145_colons_of_continued_tags. The
      *> first colon ends one line, the second begins its continuation
      *> line, and a space stands on both sides as the operator
      *> requires.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8145I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  OBJ PIC X.
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           DISPLAY OBJ :
      -    : "M".
           STOP RUN.
