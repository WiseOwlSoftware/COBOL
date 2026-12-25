      *>--- conformance-case
      *> id: set_index_outside_the_table
      *> rules: [GR-14.9.39.4-2, GR-14.9.39.4-4, 2014-GR-14.9.35.3-2,
      *>    2014-GR-14.9.35.3-4, GR-13.18.38.4-2, 2014-GR-13.18.38.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> Fails if an index is refused, or kept within the table, at an
      *> occurrence number the table does not have.
      *> §2023:14.9.39.4 GR2 and GR4 (§2014:14.9.35.3 GR2 and GR4): the
      *> index refers to the element of that occurrence number "even if
      *> that occurrence is not a valid occurrence within this table".
      *> §2023:13.18.38.4 GR2: the range of an index of a table of 5
      *> includes at least -4 (1 minus 5) to 10 (2 times 5). Each value
      *> is read back by a SET of a signed item.
      *> GR4 holds "For each occurrence of index-name-3": of the two
      *> indexes that one statement moves by 1, IX goes from 1 to 2 and JX
      *> from 3 to 4. Fails if both get the new value of the first.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SIXOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS 5 TIMES INDEXED BY IX JX.
       01 T2.
          05 E2 PIC X(3) OCCURS 5 TIMES INDEXED BY KX.
       01 N PIC S99.
       01 N-E PIC -9(2).
       01 V PIC S9 VALUE -3.
       PROCEDURE DIVISION.
       M-P.
           SET IX TO 9
           PERFORM SHOW
           SET IX UP BY 1
           PERFORM SHOW
           SET JX TO IX
           SET IX TO 1
           SET KX TO JX
           SET IX TO KX
           PERFORM SHOW
           SET IX TO V
           PERFORM SHOW
           SET IX DOWN BY 1
           PERFORM SHOW
           SET IX UP BY 6
           PERFORM SHOW
           SET IX TO 1
           SET JX TO 3
           SET IX JX UP BY 1
           PERFORM SHOW
           SET IX TO JX
           PERFORM SHOW
           STOP RUN.
       SHOW.
           SET N TO IX
           MOVE N TO N-E
           DISPLAY N-E.
