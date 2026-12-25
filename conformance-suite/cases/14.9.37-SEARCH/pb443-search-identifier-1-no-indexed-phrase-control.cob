      *>--- conformance-case
      *> id: pb443-search-identifier-1-no-indexed-phrase-control
      *> rules: [SR-14.9.37.3-2, 2002-SR-14.8.34.2-1,
      *>    2014-SR-14.9.34.2-1, 1985-SR-VI.6.22.3-1]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of pb443-search-identifier-1-no-indexed-phrase: the
      *> OCCURS clause of identifier-1 has an INDEXED phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB443SR2C.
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
           05  NE OCCURS 4 TIMES INDEXED BY NX.
               10  NKK PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1.
           SEARCH NE
               AT END CONTINUE
               WHEN NKK (1) = 03 CONTINUE
           END-SEARCH.
           DISPLAY "DONE".
           STOP RUN.
