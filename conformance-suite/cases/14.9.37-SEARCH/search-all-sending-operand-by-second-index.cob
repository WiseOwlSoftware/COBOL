      *>--- conformance-case
      *> id: search-all-sending-operand-by-second-index
      *> rules: [SR-14.9.37.3-10, 2014-SR-14.9.34.2-8,
      *>    2002-SR-14.8.34.2-8]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR10: the sending operands shall be neither
      *> keys "nor subscripted by the first index-name associated with
      *> identifier-1". Another index-name is not the first: V (JX), JX
      *> the second index-name of the table, is accepted as identifier-3
      *> and in an arithmetic expression. The elements (K, V, L) are 13A
      *> 24B 39C. JX is 2, and V (2) is 4: no K is 4 in the first
      *> search; V (2) - 1 is 3, element 3, in the second. With JX 1, V
      *> (1) is 3: element 3 again, by identifier-3. Fails if every
      *> index-name of the table is refused there, or if V is taken at
      *> the element under test (K never equals V, or V - 1).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLSECX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX JX.
             10 K  PIC 9.
             10 V  PIC 9.
             10 L  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "13A24B39C" TO T
           SET JX TO 2
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K (IX) = V (JX)
                   DISPLAY "FOUND " L (IX)
           END-SEARCH
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K (IX) = V (JX) - 1
                   DISPLAY "FOUND " L (IX)
           END-SEARCH
           SET JX TO 1
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K (IX) = V (JX)
                   DISPLAY "FOUND " L (IX)
           END-SEARCH
           STOP RUN.
