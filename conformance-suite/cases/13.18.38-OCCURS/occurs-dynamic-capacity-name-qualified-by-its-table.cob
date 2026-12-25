      *>--- conformance-case
      *> id: occurs-dynamic-capacity-name-qualified-by-its-table
      *> rules: [SR-13.18.38.3-30, 2014-SR-13.18.38.2-30]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: occurs-dynamic-capacity-name-qualified-by-its-group
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.3 SR30: if qualifiers are required,
      *> data-name-3 "shall be treated as though implicitly defined
      *> at the same level as the entry containing the OCCURS
      *> clause". C is then an item of G beside T, and no item of T.
      *> Fails if the compiler defines C as a subordinate of T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCCAPF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC ZZ9.
       01  R.
           05  G.
               10  T OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 9.
                   15  V PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE C OF T TO W
           DISPLAY "[" W "]"
           STOP RUN.
