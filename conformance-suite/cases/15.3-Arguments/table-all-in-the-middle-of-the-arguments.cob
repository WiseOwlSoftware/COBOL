      *>--- conformance-case
      *> id: table-all-in-the-middle-of-the-arguments
      *> rules: [AR-15.3-p6, AR-15.3-p7, AR-15.3-p8]
      *> accept: {from: 2023}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:15.3: "When ALL is specified as a subscript, the effect is
      *> as if each table element associated with that subscript position
      *> were specified", from left to right, the rightmost ALL varying
      *> first.
      *> CONCAT repeats argument-2 (§2023:15.18.2), and the table stands
      *> for it between two literals.
      *> ODO3 and ODO2: N is 3, then 2. NEST: two subscripts ALL, three
      *> rows of two. DYN3: a table whose capacity has grown to 3.
      *> Fails if a closing literal comes before an element, if the
      *> leftmost subscript varies first ("<acebdf>"), or if an element
      *> past the range is taken.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R7KCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N PIC 9 VALUE 3.
       01  G.
           05  W PIC X OCCURS 2 TO 5 TIMES DEPENDING ON N.
       01  T.
           05  R OCCURS 3 TIMES.
               10  X PIC X OCCURS 2 TIMES.
       01  D.
           05  E PIC X OCCURS DYNAMIC CAPACITY IN C FROM 2 TO 5.
       01  S PIC X(10).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "abc" TO G.
           MOVE "abcdef" TO T.
           MOVE FUNCTION CONCAT ("<" W (ALL) ">") TO S.
           DISPLAY "ODO3 [" S "]".
           MOVE FUNCTION CONCAT ("<" X (ALL ALL) ">") TO S.
           DISPLAY "NEST [" S "]".
           MOVE 2 TO N.
           MOVE FUNCTION CONCAT ("<" W (ALL) ">") TO S.
           DISPLAY "ODO2 [" S "]".
           MOVE "x" TO E (1).
           MOVE "y" TO E (2).
           MOVE "z" TO E (3).
           MOVE FUNCTION CONCAT ("<" E (ALL) ">") TO S.
           DISPLAY "DYN3 [" S "]".
           STOP RUN.
