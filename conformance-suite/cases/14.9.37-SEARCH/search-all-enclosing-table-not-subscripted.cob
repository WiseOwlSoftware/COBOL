      *>--- conformance-case
      *> id: search-all-enclosing-table-not-subscripted
      *> rules: [SR-14.9.37.3-3, SR-14.9.37.3-8]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: search-all-enclosing-table-not-subscripted-control
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR3 stands under ALL FORMATS; this is
      *> format 2, SEARCH ALL. The searched table H is contained in
      *> the table G, for which "the subscripting is still required".
      *> The marked statement writes no subscript for G anywhere: not
      *> on identifier-1, and not on data-name-1 in the WHEN phrase,
      *> of which SR8 says "shall be subscripted by the first
      *> index-name associated with identifier-1 along with any
      *> subscripts required to uniquely identify the data item". No
      *> program breaks SR3 alone: §2023:8.4.2.3.3 SR5 a) lets the
      *> subject of a SEARCH statement be written without a
      *> subscript. A compiler that searches the first G, or the one
      *> that GI names, accepts the statement in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SRNESTA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(6) VALUE "123789".
       01  T REDEFINES T-VALS.
           05  G OCCURS 2 TIMES INDEXED BY GI.
               10  H PIC 9 OCCURS 3 TIMES
                   ASCENDING KEY IS H INDEXED BY HI.
       PROCEDURE DIVISION.
       MAIN-P.
           SET GI TO 2
<<         SEARCH ALL H WHEN H (HI) = 8
               DISPLAY "FOUND"
           END-SEARCH
           STOP RUN.
