      *>--- conformance-case
      *> id: search-all-expression-later-item-uses-index-control
      *> rules: [2002-SR-14.8.34.2-8, 2014-SR-14.9.34.2-8,
      *>    SR-14.9.37.3-10]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of search-all-expression-later-item-uses-index:
      *> both identifiers of the expression have a literal as the
      *> subscript. V (1) is 1 and V (2) is 3, so the key looked for
      *> is 4, that of the second element.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLXLC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES
               ASCENDING KEY IS K1
               INDEXED BY IX.
             10 K1 PIC 9.
             10 V  PIC 9.
             10 W  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "11A43B70C" TO T
           SEARCH ALL E WHEN K1 (IX) = V (1) + V (2)
                   DISPLAY "HIT " W (IX)
           END-SEARCH
           STOP RUN.
