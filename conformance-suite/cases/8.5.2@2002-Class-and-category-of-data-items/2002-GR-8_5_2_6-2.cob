      *>--- conformance-case
      *> id: 2002-GR-8_5_2_6-2
      *> rules: [2002-GR-8.5.2.6-2, 2014-GR-8.5.2.7-2]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.5.2.6 GR2 (Class and category of data items and
      *> literals): "An index function" is a data item of category
      *> index. MAX of index data items is one (2002:15.47, function
      *> type Index), so it is not a numeric operand of the arithmetic
      *> expression (2002:8.8.1), and the compiler refuses the COMPUTE.
      *> The function is not a user-defined one that returns an index
      *> data item: 2002:13.16.58.2 SR9 forbids that (kb/Work PB7882).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAINP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D1 USAGE INDEX.
       01 D2 USAGE INDEX.
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           COMPUTE N = FUNCTION MAX(D1 D2) + 1
           DISPLAY N
           STOP RUN.
       END PROGRAM MAINP.
