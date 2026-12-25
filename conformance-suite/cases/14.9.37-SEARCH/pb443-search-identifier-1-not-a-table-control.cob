*>--- conformance-case
*> id: pb443-search-identifier-1-not-a-table-control
*> rules: [SR-14.9.37.3-2, 2002-SR-14.8.34.2-1, 2014-SR-14.9.34.2-1]
*> accept: {from: 2002}
*> source-format: free
*>---
*> The control of
*> pb443-search-identifier-1-not-a-table:
*> the same program with the violation removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB443SR2BC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 4 TIMES INDEXED BY IX.
               10  K PIC 99.
       01  PLAIN PIC X(4).
       01  NEST.
           05  OUTER OCCURS 2 TIMES INDEXED BY OX.
               10  INNER OCCURS 4 TIMES INDEXED BY IX3.
                   15  NK PIC 99.
       01  NOIX.
           05  NE OCCURS 4 TIMES.
               10  NKK PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1.
           SEARCH E
               AT END CONTINUE
               WHEN K (IX) = 03 CONTINUE
           END-SEARCH.
           STOP RUN.
