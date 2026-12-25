      *>--- conformance-case
      *> id: suite23_table_value_literals
      *> rules: [SR-13.18.63.3-16, SR-13.18.63.3-18,
      *>    GR-13.18.63.4-7, SR-13.18.63.3-11, SR-13.18.63.3-6]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR16 applies the rules of format 1 to the
      *> literals of a table. SR10: a boolean table has boolean
      *> literals, no longer than the item. SR11: numeric literals are
      *> edited in a numeric-edited item; the literals of an
      *> alphanumeric-edited item are not. SR13: at the group level
      *> the literals have the category of the group, or are a
      *> figurative constant that may be moved to it. SR18: the entry
      *> has an OCCURS clause, or is subordinate to one (S-X).
      *> The literals are used in order, and again from the first
      *> where the table is longer (§2023:13.18.63.4 GR12 to GR14).
      *> Fails if one of these is refused or placed otherwise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23VTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B-G.
           05  B PIC 1(3) OCCURS 3 VALUES B"101" B"01" FROM (1).
       01  E-G.
           05  E PIC ZZ9 OCCURS 3 VALUES 7 120 FROM (1).
       01  X-G.
           05  X PIC XBX OCCURS 2 VALUES "a-b" "cde" FROM (1).
       01  R-G.
           05  R OCCURS 3 VALUES "ab1" FROM (1) ALL "*" FROM (2).
               10  R-1 PIC X(2).
               10  R-2 PIC X.
       01  S-G.
           05  S OCCURS 3.
               10  S-X PIC X VALUES "p" "q" "r" FROM (1).
               10  S-Y PIC X VALUE "-".
       PROCEDURE DIVISION.
       MAIN-P.
           IF B (1) = B"101" AND B (2) = B"010" AND B (3) = B"101"
               DISPLAY "BOOLEAN 101 010 101"
           ELSE
               DISPLAY "BOOLEAN WRONG"
           END-IF.
           DISPLAY "NUMERIC-EDITED      [" E-G "]".
           DISPLAY "ALPHANUMERIC-EDITED [" X-G "]".
           DISPLAY "GROUP               [" R-G "]".
           DISPLAY "SUBORDINATE         [" S-G "]".
           STOP RUN.
