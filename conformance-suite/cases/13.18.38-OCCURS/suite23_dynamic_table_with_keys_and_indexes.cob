      *>--- conformance-case
      *> id: suite23_dynamic_table_with_keys_and_indexes
      *> rules: [FMT-13.18.38.2, GR-13.18.38.4-3,
      *>    2014-GR-13.18.38.3-3, 2014-FMT-13.18.38.1, SR-8.5.1.9.2-p1,
      *>    2014-SR-8.5.1.6.3.1-p1, 2014-SR-13.18.38.2-6,
      *>    SR-13.18.38.3-6, 2014-SR-13.18.38.2-3, SR-13.18.38.3-3]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.38.2 format 4: a dynamic-capacity table with
      *> the CAPACITY, FROM, TO, KEY and INDEXED BY phrases. Its
      *> third element gives it the capacity three, SORT orders it
      *> by its key, and SEARCH ALL finds the value 5 with the
      *> index. A compiler that drops the KEY phrase refuses the
      *> SORT or leaves the order 5, 7, 3.
      *> §2023:13.18.38.4 GR3 (§2014:13.18.38.3 GR3): the KEY phrase
      *> gives the order for the SORT and for the SEARCH ALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S23DKI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  E PIC 9 OCCURS DYNAMIC CAPACITY IN CAP
                 FROM 1 TO 9 ASCENDING KEY IS E INDEXED BY X.
       01  I-N PIC 9.
       01  I-X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E (1)
           MOVE 7 TO E (2)
           MOVE 3 TO E (3)
           SORT E
           PERFORM VARYING X FROM 1 BY 1 UNTIL X > CAP
               MOVE E (X) TO I-X
               DISPLAY I-X
           END-PERFORM
           SEARCH ALL E
               AT END DISPLAY "NOT FOUND"
               WHEN E (X) = 5
                   SET I-N TO X
                   MOVE I-N TO I-X
                   DISPLAY "FOUND AT " I-X
           END-SEARCH
           STOP RUN.
