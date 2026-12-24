      *>--- conformance-case
      *> id: suite14_zero_length_literal
      *> rules: [GR-8.5.4-8, 2014-GR-8.5.4-8]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:8.5.4 p1: "A zero-length item is a data item or a
      *> literal whose minimum length is zero and whose length at
      *> runtime is zero." Item 8 of its list is a zero-length
      *> literal.
      *> Its length is 0. DISPLAY transfers no data for it
      *> (§2014:14.9.10.3 GR1), and moved to an item of fixed length
      *> it is SPACE (§2014:14.9.24.3 GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S14ZLLIT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L PIC 9.
       01 X PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH ("") TO L
           IF L = 0 DISPLAY "LENGTH 0"
           ELSE DISPLAY "LENGTH NOT 0" END-IF
           MOVE FUNCTION LENGTH ('') TO L
           IF L = 0 DISPLAY "LENGTH 0"
           ELSE DISPLAY "LENGTH NOT 0" END-IF
           DISPLAY "[" "" "]"
           MOVE "" TO X
           DISPLAY "[" X "]"
           STOP RUN.
