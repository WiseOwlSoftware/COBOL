      *>--- conformance-case
      *> id: fixed_table_in_a_constant_record
      *> rules: [2014-SR-13.18.38.2-19]
      *> accept: [2014]
      *> source-format: fixed
      *>---
      *> §2014:13.18.38.2 SR19: "A format 2 OCCURS clause shall not be
      *> specified in any data item subordinate to a data item
      *> described with the CONSTANT RECORD clause." Format 2 is the
      *> table with DEPENDING ON. The legal forms: a format 1 table
      *> subordinate to a constant record, as an elementary item and
      *> as a group, and a format 2 table in a record with no such
      *> clause. The content of the constant record is as INITIALIZE
      *> with the VALUE phrase sets it (§2014:13.18.15.3 GR1): T is
      *> A in its three occurrences, V is B in its two and U is Z.
      *> The format 2 table has 2 of its 5 occurrences: 2 characters.
      *> Fails if a compiler refuses every OCCURS clause under a
      *> constant record, or a format 2 table outside one. The form
      *> the rule forbids is pb1262-constant-record-occurs-depending.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTTAB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  K CONSTANT RECORD.
           05  T PIC X OCCURS 3 TIMES VALUE "A".
           05  G OCCURS 2 TIMES.
               10  V PIC X VALUE "B".
           05  U PIC X VALUE "Z".
       01  N PIC 9 VALUE 2.
       01  L PIC 9 VALUE 0.
       01  W.
           05  X PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY K
           DISPLAY T (3) V (2) U
           MOVE ALL "Y" TO W
           DISPLAY W
           MOVE FUNCTION LENGTH (W) TO L
           IF L = 2
               DISPLAY "TWO OCCURRENCES"
           ELSE
               DISPLAY "WRONG LENGTH"
           END-IF
           STOP RUN.
