      *>--- conformance-case
      *> id: search_varying_item_identified_once
      *> rules: [1985-GR-IV.4.3.8-p4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB9731. Unless the rules of the statement say
      *> otherwise, the subscripting of its identifiers is evaluated
      *> "only once as the first operation of the execution of that
      *> statement" (§1985:IV.4.3.8). No rule of SEARCH says otherwise
      *> of the item of the VARYING phrase (§1985:VI.6.22.4),
      *> so it is one item for the whole search. J is the
      *> first element of N, and it is the subscript of the item: N (J)
      *> is N (1) when the search begins. The search goes on twice,
      *> from A to B and from B to C, so N (1) becomes 3 and no other
      *> element changes. Fails if N (J) is identified again at each
      *> step: the first step makes J 2, and the second one then
      *> changes N (2), which gives 221.
      *> The second search begins at the third element and goes on
      *> once: J is 3, so N (3) becomes 2 and N (1) stays 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRCHVID1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 COUNTS.
           05 N PIC 9 OCCURS 3 TIMES.
       01 J REDEFINES COUNTS PIC 9.
       01 LETTERS.
           05 X PIC X OCCURS 4 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       P1.
           MOVE "ABCD" TO LETTERS.
           MOVE "111" TO COUNTS.
           SET IX TO 1.
           SEARCH X VARYING N (J)
               AT END DISPLAY "NOT FOUND"
               WHEN X (IX) = "C" DISPLAY "FOUND " X (IX).
           DISPLAY "COUNTS " COUNTS.
           MOVE "311" TO COUNTS.
           SET IX TO 3.
           SEARCH X VARYING N (J)
               AT END DISPLAY "NOT FOUND"
               WHEN X (IX) = "D" DISPLAY "FOUND " X (IX).
           DISPLAY "COUNTS " COUNTS.
           STOP RUN.
