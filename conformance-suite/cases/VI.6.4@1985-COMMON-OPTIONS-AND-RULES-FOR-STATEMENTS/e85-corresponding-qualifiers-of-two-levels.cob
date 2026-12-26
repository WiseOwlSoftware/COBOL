      *>--- conformance-case
      *> id: e85-corresponding-qualifiers-of-two-levels
      *> rules: [1985-GR-VI.6.4.3-1, 1985-GR-VI.6.4.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.4.3 GR1: the two data items "have the same data-name
      *> and the same qualifiers up to, but not including, D1 and D2."
      *> QUALIFIERS: X is in GS of GA in D1 and in GS of GC in D2, so
      *> it does not correspond and stays 8; Y is in GT of GB in both,
      *> so it becomes 2. Fails if the data-name and the nearest
      *> qualifier alone are compared (12).
      *> §1985:VI.6.4.3 GR4: an item that contains a REDEFINES or an
      *> OCCURS clause is ignored, "as well as those data items
      *> subordinate to the data item that contains the REDEFINES,
      *> OCCURS, or USAGE IS INDEX clause."
      *> REDEFINES: in D3 the item V stands in S, a group without the
      *> clause, and S in R, which has REDEFINES: V OF D4 stays 8 and A
      *> becomes 2. OCCURS: in D6 the item U stands in Q, a group
      *> without the clause, and Q in T, which has OCCURS 2 TIMES: both
      *> occurrences stay (5 and 6) and B becomes 4.
      *> Fails if the clause is looked for in the item and in the group
      *> directly above it alone (12, 364).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. E85CORRQ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D1.
           05  GA.
               10  GS.
                   15  X PIC X VALUE "1".
           05  GB.
               10  GT.
                   15  Y PIC X VALUE "2".
       01  D2.
           05  GC.
               10  GS.
                   15  X PIC X VALUE "8".
           05  GB.
               10  GT.
                   15  Y PIC X VALUE "9".
       01  D3.
           05  W PIC X VALUE "1".
           05  R REDEFINES W.
               10  S.
                   15  V PIC X.
           05  A PIC X VALUE "2".
       01  D4.
           05  R.
               10  S.
                   15  V PIC X VALUE "8".
           05  A PIC X VALUE "9".
       01  D5.
           05  T.
               10  Q.
                   15  U PIC X VALUE "3".
           05  B PIC X VALUE "4".
       01  D6.
           05  T OCCURS 2 TIMES.
               10  Q.
                   15  U PIC X.
           05  B PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE CORRESPONDING D1 TO D2.
           DISPLAY "QUALIFIERS " D2.
           MOVE CORRESPONDING D3 TO D4.
           DISPLAY "REDEFINES " D4.
           MOVE "567" TO D6.
           MOVE CORRESPONDING D5 TO D6.
           DISPLAY "OCCURS " D6.
           STOP RUN.
