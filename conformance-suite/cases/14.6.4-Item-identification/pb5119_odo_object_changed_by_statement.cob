      *>--- conformance-case
      *> id: pb5119_odo_object_changed_by_statement
      *> rules: [GR-14.6.4-6, GR-14.9.25.4-1, GR-14.9.43.4-8, GR-14.9.48.4-11, GR-14.9.37.4-4,
      *>    1985-FMT-VI.6.25.2, 1985-FMT-VI.6.27.2, 1985-SR-VI.6.27.3-2,
      *>    2002-GR-14.8.24.3-1, 2014-GR-14.9.24.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB5119 review R1-1, the sibling sweep - a statement that stores into the OCCURS DEPENDING ON object of
      *> one of its own operands.  Every answer below is the same at every edition.
      *>
      *> §2023:14.6.4 (checked with scripts/spec/cite.py --check): item identification, step 6 "length evaluation for an
      *> occurs-depending group item", is done "as the first operation of the execution of that statement" unless
      *> otherwise specified; §2023:13.18.38.4 GR8 a (checked) uses data-name-1's value "at the start of the operation",
      *> as §1985:VI.5.8.4 GR3 a (checked) does at COBOL-85.
      *>
      *> N grows in every line, and no occurrence above the count is read (§2023:13.18.38.4 GR7: its content is undefined).
      *>
      *> L1 STRING "XYZ" INTO G WITH POINTER N, N = 1: G is identified at length 1 (§2023:14.9.43.4 GR8, checked: a
      *>    pointer that "exceeds the number of character positions in the data item referenced by identifier-3" stops
      *>    the transfer).  "X" moves to position 1, N becomes 2, 2 exceeds 1: overflow.  N 2; at N = 1 the record is HX.
      *> L2 UNSTRING G DELIMITED "," INTO N W, N = 5, G = "6,XYZ": G is examined at the length it was identified with
      *>    (§2023:14.9.48.4 GR11, checked), so storing 6 into N does not lengthen it: N 6, W XYZ.
      *> L3 MOVE G TO N W, N = 3, G = "5AB": "The length of the data item referenced by identifier-1 is evaluated only
      *>    once, immediately before the data is moved to the first of the receiving operands" (§2023:14.9.25.4 GR1,
      *>    checked; §1985:VI.6.19.4 GR2, checked, says the same): N 5, W 5AB.
      *> L4 MOVE S TO N G, S = "123454", N = 1: "Item identification for identifier-2 is performed immediately before
      *>    the data is moved to the respective data item" (§2023:14.9.25.4 GR1; §1985:VI.6.19.4 GR2: "Any length
      *>    evaluation ... associated with identifier-2 is evaluated immediately before the data is moved to the
      *>    respective data item"), so G receives at N = 4: H1234, where a length taken at the start stores the 1 only.
      *> L5 SEARCH TE VARYING N, N = 2, the search index at 1: N is incremented with the index (§2023:14.9.37.4 GR3 b 2,
      *>    checked), and each new index setting is tested against "the permissible range of occurrence values"
      *>    (§2023:14.9.37.4 GR4; §1985:VI.6.22.4 GR2 b, both checked), the current value of data-name-1
      *>    (§2023:13.18.38.4 GR7, checked).  TE is a table element, not an occurs-depending group, so step 6 of 14.6.4
      *>    does not fix it.  The condition tests the index: 5 is within N = 6: FOUND N 6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5119SIBS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9.
       01  W   PIC X(6).
       01  S   PIC X(6).
       01  R.
           05  H  PIC X.
           05  G.
               10  E  PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       01  T.
           05  TE PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N
                  INDEXED BY IX.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 6 TO N. MOVE "H......" TO R. MOVE 1 TO N.
           STRING "XYZ" DELIMITED SIZE INTO G WITH POINTER N
               ON OVERFLOW DISPLAY "L1 OVERFLOW"
           END-STRING.
           MOVE N TO N-E
           DISPLAY "L1 " N-E.
           MOVE 1 TO N. DISPLAY "L1 " R.
           MOVE 6 TO N. MOVE "H6,XYZW" TO R. MOVE SPACES TO W.
           MOVE 5 TO N.
           UNSTRING G DELIMITED "," INTO N W.
           MOVE N TO N-E
           DISPLAY "L2 " N-E " " W.
           MOVE 6 TO N. MOVE "H5ABCDE" TO R. MOVE 3 TO N.
           MOVE G TO N W.
           MOVE N TO N-E
           DISPLAY "L3 " N-E " " W.
           MOVE 6 TO N. MOVE "H......" TO R. MOVE "123454" TO S.
           MOVE 1 TO N.
           MOVE S TO N G.
           MOVE N TO N-E
           DISPLAY "L4 " N-E " " R.
           MOVE 2 TO N. MOVE "AB" TO T.
           SET IX TO 1.
           SEARCH TE VARYING N
               AT END
               MOVE N TO N-E
               DISPLAY "L5 END N " N-E
               WHEN IX = 5
               MOVE N TO N-E
               DISPLAY "L5 FOUND N " N-E
           END-SEARCH.
           STOP RUN.
