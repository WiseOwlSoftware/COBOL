      *>--- conformance-case
      *> id: group-value-item-national-by-its-picture
      *> rules: [SR-13.18.63.3-14, 2014-SR-13.18.63.2-13,
      *>    2002-SR-13.16.61.2-12]
      *> flag: {kind: syntax, at: {from: 2002}, conflict: "the
      *>    VALUE clause of G and the picture of Y, which
      *>    implies usage national"}
      *> control:
      *>    group-value-item-national-by-its-picture-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR14 (§2014:13.18.63.2 SR13, §2002:13.16.61.2
      *> SR12): "all data items subordinate to an alphanumeric group
      *> item shall be explicitly or implicitly described with usage
      *> DISPLAY." Y has no USAGE clause, and the symbol N of its
      *> picture implies usage national. The literal does not exceed
      *> the group. Fails if an item without a USAGE clause is taken as
      *> one of usage DISPLAY.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GVNPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 G VALUE "AB".
          05 X PIC X(2).
<<        05 Y PIC N(2).
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "[" X "]"
           STOP RUN.
