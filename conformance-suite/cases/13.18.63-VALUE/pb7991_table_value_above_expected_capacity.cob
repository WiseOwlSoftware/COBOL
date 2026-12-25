      *>--- conformance-case
      *> id: pb7991_table_value_above_expected_capacity
      *> rules: [GR-13.18.63.4-16, GR-13.18.63.4-13, GR-13.18.63.4-12,
      *>     SR-13.18.63.3-20, SR-13.18.63.3-21, 2014-GR-13.18.63.3-16,
      *>    2014-SR-13.18.63.2-17, 2014-SR-13.18.63.2-18,
      *>    2014-GR-13.18.63.3-12]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.63.4 GR16a (§2014:13.18.63.3 GR16a): "the
      *> initial capacity is increased, if necessary, to the value of
      *> the corresponding subscript-2, provided that this value does
      *> not lie outside the range defined by the minimum and expected
      *> capacity specified in the OCCURS clause. If the value of
      *> subscript-2 lies outside this range, the initial capacity is
      *> unchanged." So a subscript-2 above the expected capacity is
      *> legal. SR20 and SR21 bound a subscript by "the maximum number
      *> of occurrences specified in the OCCURS clause", which a
      *> dynamic-capacity table's clause does not specify: its TO
      *> phrase gives the expected capacity, "which may be exceeded"
      *> (§2023:8.5.1.9.1), and its highest occurrence number is
      *> implementor-defined (§2023:8.4.2.3.4 GR2).
      *> DERIVATION. D-T, the control, has TO (4), in the range 2 to
      *> 4: capacity 4. A-T has TO (6) and B-T FROM (6) TO (7),
      *> outside it: capacity 2, the minimum. A-T(1) and (2) are "a"
      *> and "b" (GR12). A store into A-T(7) creates occurrences 3 to
      *> 7, and the INITIALIZED phrase gives those not stored their
      *> VALUE (§2023:8.5.1.9.5): GR13 reuses a, b, c until occurrence
      *> 6. INITIALIZE A-G ALL TO VALUE writes the same six and leaves
      *> occurrence 7, which no VALUE names. B-T(1) and (5) have no
      *> VALUE and are spaces, (6) and (7) are "a".
      *> C-Q: from (1 3) the elements are (1 3), (1 4), then GR12
      *> carries at the expected capacity, 4, to (2 1), and GR13 goes
      *> on until (2 6) is initialized: a b, then c d e a b c.
      *> WHY IT CAN FAIL. A compiler that takes the expected capacity
      *> as the maximum refuses the program; one that raises the
      *> capacity to subscript-2 shows 6 and 7; one that forgets the
      *> literals above the initial capacity leaves spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7991A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A-G.
           05 A-T PIC X OCCURS DYNAMIC CAPACITY IN A-C FROM 2 TO 4
              INITIALIZED VALUES "a" "b" "c" FROM (1) TO (6).
       01 B-G.
           05 B-T PIC X OCCURS DYNAMIC CAPACITY IN B-C FROM 2 TO 4
              INITIALIZED VALUE "a" FROM (6) TO (7).
       01 C-G.
           05 C-R OCCURS 2.
             10 C-Q PIC X OCCURS DYNAMIC CAPACITY IN C-C FROM 1 TO 4
              INITIALIZED VALUES "a" "b" "c" "d" "e"
              FROM (1 3) TO (2 6).
       01 D-G.
           05 D-T PIC X OCCURS DYNAMIC CAPACITY IN D-C FROM 2 TO 4
              VALUE "a" FROM (1) TO (4).
       01 N PIC 99.
       01 N-X REDEFINES N PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           MOVE D-C TO N
           DISPLAY "D CAPACITY " N-X
           MOVE A-C TO N
           DISPLAY "A CAPACITY " N-X " [" A-T(1) A-T(2) "]"
           MOVE "x" TO A-T(7)
           MOVE A-C TO N
           DISPLAY "A GROWN TO " N-X " [" A-T(1) A-T(2) A-T(3) A-T(4)
              A-T(5) A-T(6) A-T(7) "]"
           MOVE "z" TO A-T(1) A-T(5)
           INITIALIZE A-G ALL TO VALUE
           DISPLAY "A TO VALUE [" A-T(1) A-T(2) A-T(3) A-T(4) A-T(5)
              A-T(6) A-T(7) "]"
           MOVE B-C TO N
           DISPLAY "B CAPACITY " N-X
           MOVE "x" TO B-T(8)
           DISPLAY "B GROWN [" B-T(1) B-T(5) B-T(6) B-T(7) B-T(8) "]"
           MOVE "x" TO C-Q(1 5)
           MOVE "x" TO C-Q(2 7)
           DISPLAY "C1 [" C-Q(1 1) C-Q(1 2) C-Q(1 3) C-Q(1 4)
              C-Q(1 5) "]"
           DISPLAY "C2 [" C-Q(2 1) C-Q(2 2) C-Q(2 3) C-Q(2 4)
              C-Q(2 5) C-Q(2 6) C-Q(2 7) "]"
           STOP RUN.
       END PROGRAM P7991A.
