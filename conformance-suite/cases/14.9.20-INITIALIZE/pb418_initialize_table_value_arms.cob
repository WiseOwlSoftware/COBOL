*>--- conformance-case
*> id: pb418_initialize_table_value_arms
*> rules: [GR-14.9.20.4-5, GR-14.9.20.4-6, 2014-GR-14.9.19.3-5, 2014-GR-14.9.19.3-6, 2002-GR-14.8.19.3-6]
*> accept: [2002, 2014]
*> source-format: free
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB418TV.
      *> kb/Work PB418 — the INITIALIZE VALUE phrase over a Format 2 (table) VALUE clause, at the introduction
      *> edition of the table VALUE clause and of the TO VALUE / THEN TO DEFAULT phrases (COBOL-2002).
      *>
      *> §2002:14.8.19.3 GR5c.1.b: an item qualifies by the VALUE phrase when "A data-item format or table format
      *> VALUE clause is specified in the data description entry of the elementary data item."
      *> GR6a3: "If the data item is a table element, the literal in the VALUE clause that corresponds to the
      *> occurrence being initialized determines the sending-operand."
      *> GR6b: "If the data item does not qualify as a receiving-operand because of the VALUE phrase, but does
      *> qualify because of the REPLACING phrase", its sender is the REPLACING literal.
      *> GR6c: "If the data item does not qualify in accordance with general rules 6a and 6b" - the category fill,
      *> alphanumeric SPACES, numeric ZEROES. GR5c3 "The DEFAULT phrase is specified"; GR5c4 "Neither the
      *> REPLACING phrase nor the VALUE phrase is specified."
      *>
      *> T1's VALUE gives "AA" "BB" FROM (1) TO (4): §2002:13.16.61.3 GR13 "If the TO phrase is specified, all
      *> occurrences of literal-1 are reused, in the order specified", so the occurrences hold AA BB AA BB and each
      *> takes the literal of its own occurrence under GR6a3. C1 has no VALUE clause, so in one statement T1 and C1
      *> take different arms of GR5c/GR6. C1's initial content is undefined, so line 0 does not show it.
      *>
      *> EXPECTED, DERIVED FROM THE RULES ABOVE:
      *>   0[AA|BB|AA|BB|42]       initial state from the VALUE clauses.
      *>   1[AA|BB|AA|BB|42|ZZ]    ALL TO VALUE: every T1 occurrence and N1 qualify by GR5c1b, GR6a3 restores
      *>                           them; C1 fails GR5c1b, GR5c2, GR5c3 and GR5c4, is no receiving-operand, keeps ZZ.
      *>   2[AA|BB|AA|BB|42|  ]    ALL TO VALUE THEN TO DEFAULT: T1 and N1 still take GR6a; C1 qualifies by GR5c3
      *>                           and takes GR6c's alphanumeric SPACES.
      *>   3[XY|XY|XY|XY|07|XY]    REPLACING ALPHANUMERIC alone: every alphanumeric item qualifies by GR5c2 and takes
      *>                           the GR6b sender. N1 is numeric, not named, and GR5c4 is false, so it keeps 07.
      *>   4[AA|BB|AA|BB|42|XY]    ALL TO VALUE REPLACING ALPHANUMERIC: GR6a beats GR6b for T1; C1 takes GR6b.
      *>   5[AA|BB|AA|BB|42|XY]    ... THEN TO DEFAULT added: GR6b still beats GR6c for C1, so it stays XY.
      *>   6[123|456]              a TWO-dimensional table VALUE: §2002:13.16.61.3 GR12 steps the least inclusive
      *>                           subscript first; GR6a3 applies per occurrence.
      *>   7[000|000]              CONTROL - the bare form reaches the same elements through GR5c4 and GR6c's
      *>                           numeric ZEROES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 T1 PIC X(2) OCCURS 4 VALUES ARE "AA" "BB" FROM (1) TO (4).
           05 N1 PIC 9(2) VALUE 42.
           05 C1 PIC X(2).
       01 G2.
           05 R2 OCCURS 2.
               10 M2 PIC 9 OCCURS 3 VALUES ARE 1 2 3 4 5 6 FROM (1 1) TO (2 3).
       01  N1-E PIC Z9.
       01  M2-E1 PIC X.
       01  M2-E2 PIC X.
       01  M2-E3 PIC X.
       01  M2-E4 PIC X.
       01  M2-E5 PIC X.
       01  M2-E6 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE N1 TO N1-E
           DISPLAY "0[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1-E "]"

           PERFORM SCRAMBLE-1
           INITIALIZE G1 ALL TO VALUE
           MOVE N1 TO N1-E
           DISPLAY "1[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1-E "|" C1 "]"

           PERFORM SCRAMBLE-1
           INITIALIZE G1 ALL TO VALUE THEN TO DEFAULT
           MOVE N1 TO N1-E
           DISPLAY "2[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1-E "|" C1 "]"

           PERFORM SCRAMBLE-1
           INITIALIZE G1 REPLACING ALPHANUMERIC DATA BY "XY"
           MOVE N1 TO N1-E
           DISPLAY "3[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1-E "|" C1 "]"

           PERFORM SCRAMBLE-1
           INITIALIZE G1 ALL TO VALUE REPLACING ALPHANUMERIC DATA BY "XY"
           MOVE N1 TO N1-E
           DISPLAY "4[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1-E "|" C1 "]"

           PERFORM SCRAMBLE-1
           INITIALIZE G1 ALL TO VALUE REPLACING ALPHANUMERIC DATA BY "XY"
               THEN TO DEFAULT
           MOVE N1 TO N1-E
           DISPLAY "5[" T1(1) "|" T1(2) "|" T1(3) "|" T1(4) "|" N1-E "|" C1 "]"

           PERFORM SCRAMBLE-2
           INITIALIZE G2 ALL TO VALUE
           MOVE M2 (1 1) TO M2-E1
           MOVE M2 (1 2) TO M2-E2
           MOVE M2 (1 3) TO M2-E3
           MOVE M2 (2 1) TO M2-E4
           MOVE M2 (2 2) TO M2-E5
           MOVE M2 (2 3) TO M2-E6
           DISPLAY "6[" M2-E1 M2-E2 M2-E3 "|"
                        M2-E4 M2-E5 M2-E6 "]"

           PERFORM SCRAMBLE-2
           INITIALIZE G2
           MOVE M2 (1 1) TO M2-E1
           MOVE M2 (1 2) TO M2-E2
           MOVE M2 (1 3) TO M2-E3
           MOVE M2 (2 1) TO M2-E4
           MOVE M2 (2 2) TO M2-E5
           MOVE M2 (2 3) TO M2-E6
           DISPLAY "7[" M2-E1 M2-E2 M2-E3 "|"
                        M2-E4 M2-E5 M2-E6 "]"
           STOP RUN.
       SCRAMBLE-1.
           MOVE "ZZ" TO T1(1) T1(2) T1(3) T1(4)
           MOVE 7 TO N1
           MOVE "ZZ" TO C1.
       SCRAMBLE-2.
           MOVE 9 TO M2(1 1) M2(1 2) M2(1 3)
           MOVE 9 TO M2(2 1) M2(2 2) M2(2 3).
