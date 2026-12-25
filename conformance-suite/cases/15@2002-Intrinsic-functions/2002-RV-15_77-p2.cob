      *>--- conformance-case
      *> id: 2002-RV-15_77-p2
      *> rules: [2002-RV-15.74-p2, 2014-RV-15.84-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type integer of TEST-DAY-YYYYDDD (§2002:15.74 p2): it is the
      *> leftmost position of a reference modification. Day 367 is in
      *> error, so the value is 2 and the character the second; 2004060
      *> is a valid day and gives 0.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INTTYPE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S PIC X(5) VALUE "ABCDE".
       01 WS-N PIC 9(3) VALUE ZERO.
       01  WS-N-E PIC ZZ9.
       PROCEDURE DIVISION.
           DISPLAY WS-S(FUNCTION TEST-DAY-YYYYDDD(2004367):1)
           COMPUTE WS-N = FUNCTION TEST-DAY-YYYYDDD(2004060)
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
