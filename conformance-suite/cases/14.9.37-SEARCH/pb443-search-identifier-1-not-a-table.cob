*>--- conformance-case
*> id: pb443-search-identifier-1-not-a-table
*> rules: [SR-14.9.37.3-2, 2002-SR-14.8.34.2-1, 2014-SR-14.9.34.2-1]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb443-search-identifier-1-not-a-table-control
*> source-format: free
*>---
*> §2023:14.9.37.3 SR2, first sentence: "The data description of identifier-1 shall contain an OCCURS clause with an
*> INDEXED phrase". PLAIN has no OCCURS clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB443SR2B.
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
           SEARCH PLAIN  *> <<
               AT END CONTINUE
               WHEN K (IX) = 03 CONTINUE
           END-SEARCH.
           STOP RUN.
