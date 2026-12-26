      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-2
      *> rules: [2002-GR-8.5.2.6-2, 2014-GR-8.5.2.7-2,
      *>    GR-8.5.2.8-2,
      *>    2002-GR-13.16.58.3-9, 2014-GR-13.18.60.3-9,
      *>    GR-13.18.60.4-10]
      *> flag: {kind: syntax, at: {from: 2002}, why: "The usage of the
      *>    arguments is in the source text"}
      *> control: 2002-GR-8_5_2_6-2-ok
      *> source-format: fixed
      *>---
      *> §2002:8.5.2.6 2) (§2014:8.5.2.7 2), §2023:8.5.2.8 2)): "An index
      *> function" is of category index. MAX of index data items is one
      *> (§2002:15.47, function type Index), so it is not numeric and is
      *> no operand of an arithmetic expression (§2002:8.8.1, §2014:8.8.1,
      *> §2023:8.8.1).
      *> The function is not a user-defined one that returns an index data
      *> item: §2002:13.16.58.2 SR9 forbids that (kb/Work PB7882).
      *> Fails if the function gives an integer that arithmetic takes.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 USAGE INDEX.
       01 D2 USAGE INDEX.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
<<         COMPUTE N = FUNCTION MAX(D1 D2) + 1
           DISPLAY N
           STOP RUN.
       END PROGRAM MAINP.
