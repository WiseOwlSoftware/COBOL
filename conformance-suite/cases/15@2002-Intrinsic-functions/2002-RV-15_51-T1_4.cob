      *>--- conformance-case
      *> id: 2002-RV-15_51-T1_4
      *> rules: [2002-RV-15.47-T1.4, 2014-RV-15.55-T1.4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> Type integer of MAX for integer arguments (§2002:15.47 Table 1
      *> row 4): it stands as the argument of FACTORIAL and of MOD,
      *> which shall be integers. Of type numeric both references are
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MAXINT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9(4).
       01 WS-I PIC S9(4) VALUE 3.
       01  WS-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
           MOVE FUNCTION MAX(WS-I 7 5) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION FACTORIAL(FUNCTION MAX(2 3 1)) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           MOVE FUNCTION MOD(FUNCTION MAX(WS-I 17) 5) TO WS-N
           MOVE WS-N TO WS-N-E
           DISPLAY WS-N-E
           STOP RUN.
