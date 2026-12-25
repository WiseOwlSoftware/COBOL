      *>--- conformance-case
      *> id: suite02_occurs_keys_and_indexes_repeated
      *> rules: [2002-FMT-13.16.36.1, FMT-13.18.38.2, FMT-14.9.37.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2002:13.16.36.1, §2023:13.18.38.2: a KEY phrase names one
      *> or several items, the phrase may be repeated, and INDEXED
      *> BY names one or several indexes. SORT of the table orders
      *> it by A, then B, both ascending, then C descending. SEARCH
      *> ALL uses the first index, and Y is set apart from it. A
      *> compiler that drops the second name of the first phrase,
      *> or the second phrase, prints the rows in another order.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02OKI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 4 ASCENDING KEY IS A B
                 DESCENDING KEY IS C INDEXED BY X Y.
               10  A PIC 9.
               10  B PIC 9.
               10  C PIC 9.
       01  I-N PIC 9.
       01  I-X PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "221112111113" TO T
           SORT E
           DISPLAY T
           SET Y TO 2
           SEARCH ALL E
               AT END DISPLAY "NOT FOUND"
               WHEN A (X) = 2 AND B (X) = 2 AND C (X) = 1
                   SET I-N TO X
                   MOVE I-N TO I-X
                   DISPLAY "FOUND AT " I-X
           END-SEARCH
           SET I-N TO Y
           MOVE I-N TO I-X
           DISPLAY "Y IS " I-X
           STOP RUN.
