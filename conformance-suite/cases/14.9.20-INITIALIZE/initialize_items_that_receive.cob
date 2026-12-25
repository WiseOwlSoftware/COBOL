      *>--- conformance-case
      *> id: initialize_items_that_receive
      *> rules: [GR-14.9.20.4-5, 2014-GR-14.9.19.3-5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.4 GR5: which items of the group receive a value.
      *> A has a VALUE clause (AB), B has none, the FILLER has FF, and
      *> the table T has a value for occurrences 1 and 2 of 3 (E1, E2).
      *> Every one of them holds xx before each statement, and V shows
      *> them in that order.
      *> 1: ALL TO VALUE reaches the items with a VALUE clause that are
      *> not FILLER, and of T the occurrences with a value (GR5 a2, c1).
      *> 2: the DEFAULT phrase adds the others, but not the FILLER (GR5
      *> c3).
      *> 3: WITH FILLER adds the FILLER.
      *> 4: REPLACING ALPHANUMERIC reaches every alphanumeric item (GR5
      *> c2).
      *> 5: ALL TO VALUE has precedence over REPLACING (GR6 a, b).
      *> 6: NUMERIC TO VALUE reaches no item: none is numeric.
      *> 7: neither VALUE nor REPLACING: every item but the FILLER (GR5
      *> c4).
      *> The index data item IXD of the group H is not a valid receiving
      *> operand of a MOVE (GR5 a1), so INITIALIZE H gives C spaces and
      *> IXD still equals the index IX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIRECV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05 A PIC X(2) VALUE "AB".
           05 B PIC X(2).
           05 FILLER PIC X(2) VALUE "FF".
           05 T PIC X(2) OCCURS 3 TIMES
              VALUES ARE "E1" "E2" FROM (1) TO (2).
       01  V REDEFINES G.
           05 VA PIC X(2).
           05 VB PIC X(2).
           05 VF PIC X(2).
           05 VT PIC X(2) OCCURS 3 TIMES.
       01  H.
           05 C PIC X(2) VALUE "CC".
           05 IXD USAGE INDEX.
       01  U.
           05 UE PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 4
           SET IXD TO IX
           PERFORM FILL-IT
           INITIALIZE G ALL TO VALUE
           DISPLAY "1 " WITH NO ADVANCING
           PERFORM SHOW-IT
           INITIALIZE G ALL TO VALUE THEN TO DEFAULT
           DISPLAY "2 " WITH NO ADVANCING
           PERFORM SHOW-IT
           INITIALIZE G WITH FILLER ALL TO VALUE THEN TO DEFAULT
           DISPLAY "3 " WITH NO ADVANCING
           PERFORM SHOW-IT
           INITIALIZE G REPLACING ALPHANUMERIC DATA BY "zz"
           DISPLAY "4 " WITH NO ADVANCING
           PERFORM SHOW-IT
           INITIALIZE G ALL TO VALUE
               THEN REPLACING ALPHANUMERIC DATA BY "zz"
           DISPLAY "5 " WITH NO ADVANCING
           PERFORM SHOW-IT
           INITIALIZE G NUMERIC TO VALUE
           DISPLAY "6 " WITH NO ADVANCING
           PERFORM SHOW-IT
           INITIALIZE G
           DISPLAY "7 " WITH NO ADVANCING
           PERFORM SHOW-IT
           INITIALIZE H
           DISPLAY "[" C "]"
           IF IXD = IX
               DISPLAY "INDEX DATA ITEM UNCHANGED"
           END-IF
           STOP RUN.
       FILL-IT.
           MOVE "xx" TO VA VB VF VT (1) VT (2) VT (3).
       SHOW-IT.
           DISPLAY VA "|" VB "|" VF "|" VT (1) "|" VT (2) "|" VT (3)
               "|"
           PERFORM FILL-IT.
