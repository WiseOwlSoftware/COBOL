      *>--- conformance-case
      *> id: screen-from-table-element-without-occurs
      *> rules: [2002-SR-8.4.1.2.2-5, 2014-SR-8.4.1.2.2-5,
      *>    SR-8.4.2.3.3-5]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: screen_from_subscripted_table_element
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:8.4.1.2.2 SR5 e (§2014:8.4.1.2.2 SR5 f, §2023:8.4.2.3.3
      *> SR5 f): a table element needs no subscript "In the FROM, TO, or
      *> USING clause of a screen description entry when the subject of
      *> the entry has an OCCURS clause." The marked entry has no OCCURS
      *> clause and stands in no table, so "Each table element reference
      *> shall be subscripted" holds for TE.
      *> Fails if every FROM clause of the screen section is exempt.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SCRFTE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TB.
           05  TE PIC X(3) OCCURS 3 TIMES.
       SCREEN SECTION.
       01  S1.
<<         05  LINE 1 COLUMN 1 PIC X(3) FROM TE.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "ACCEPTED"
           STOP RUN.
