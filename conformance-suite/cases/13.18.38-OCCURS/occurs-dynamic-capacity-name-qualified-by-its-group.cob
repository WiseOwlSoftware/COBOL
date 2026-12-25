      *>--- conformance-case
      *> id: occurs-dynamic-capacity-name-qualified-by-its-group
      *> rules: [SR-13.18.38.3-30, 2014-SR-13.18.38.2-30]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> The control of
      *> occurs-dynamic-capacity-name-qualified-by-its-table: C is
      *> qualified by G, the group that holds T. The capacity at the
      *> start is the minimum one, 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCAPO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC ZZ9.
       01  R.
           05  G.
               10  T OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 9.
                   15  V PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE C OF G TO W
           DISPLAY "[" W "]"
           STOP RUN.
