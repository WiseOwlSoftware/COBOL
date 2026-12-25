      *>--- conformance-case
      *> id: initialize_without_the_optional_words
      *> rules: [FMT-14.9.20.2, 2014-FMT-14.9.19.1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:14.9.20.2: INITIALIZE {identifier-1} ... [WITH FILLER]
      *> [{ALL | category-name} TO VALUE] [THEN REPLACING
      *> {category-name DATA BY {identifier-2 | literal-1}} ...] [THEN
      *> TO DEFAULT]. The words WITH, TO, DATA and THEN are not
      *> underlined, and no statement of this program has one of them.
      *> Each line shows the group between brackets after a statement,
      *> with X(2) A1, X(2) FILLER, X(2) A2 VALUE "VV" and 99 N1 VALUE
      *> 42, all filled with "zz" and 77 before. (GR4 to GR6: FILLER
      *> takes part only where the FILLER phrase is written; a VALUE
      *> phrase gives an item its VALUE; DEFAULT gives spaces and
      *> zeros to the items that no phrase before it changes.)
      *> 1 FILLER: all items to the defaults.
      *> 2 ALL VALUE: A2 and N1 alone have a VALUE.
      *> 3 NUMERIC VALUE: N1 alone.
      *> 4 REPLACING with two categories: A1 and A2, N1.
      *> 5 DEFAULT after VALUE: A2 and N1 their VALUE, A1 spaces.
      *> 6 REPLACING with two category-names before one BY (one or more
      *> may be specified, §2023:5.2.6.4): A1 and A2, N1.
      *> Fails if one of the words is required, or if a REPLACING item
      *> takes one category-name only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INIOPTW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A1 PIC X(2).
           05  FILLER PIC X(2).
           05  A2 PIC X(2) VALUE "VV".
           05  N1 PIC 99 VALUE 42.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "zzzzzz77" TO G
           INITIALIZE G FILLER
           DISPLAY "1 [" G "]"
           MOVE "zzzzzz77" TO G
           INITIALIZE G ALL VALUE
           DISPLAY "2 [" G "]"
           MOVE "zzzzzz77" TO G
           INITIALIZE G NUMERIC VALUE
           DISPLAY "3 [" G "]"
           MOVE "zzzzzz77" TO G
           INITIALIZE G REPLACING ALPHANUMERIC BY "QR"
               NUMERIC BY 5
           DISPLAY "4 [" G "]"
           MOVE "zzzzzz77" TO G
           INITIALIZE G ALL VALUE DEFAULT
           DISPLAY "5 [" G "]"
           MOVE "zzzzzz77" TO G
           INITIALIZE G REPLACING ALPHANUMERIC NUMERIC BY 5
           DISPLAY "6 [" G "]"
           STOP RUN.
