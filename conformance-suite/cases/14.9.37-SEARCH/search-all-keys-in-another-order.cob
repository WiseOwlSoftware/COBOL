      *>--- conformance-case
      *> id: search-all-keys-in-another-order
      *> rules: [SR-14.9.37.3-11, 2014-SR-14.9.34.2-9,
      *>    2002-SR-14.8.34.2-9]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.37.3 SR11: when a key is referenced, "all preceding
      *> data-names in that KEY phrase or their associated
      *> condition-names shall also be referenced". The rule says that
      *> they are referenced, not in what order: here the WHEN phrase
      *> names K3, K1 and K2, then K2 and K1, of the KEY phrase K1 K2
      *> K3. Only element 3 holds 1 2 3, and only element 4 has 2 in K1
      *> and 1 in K2. Fails if the conditions are matched to the KEY
      *> phrase by position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SALLORDR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K1 K2 K3
               INDEXED BY IX.
             10 K1 PIC 9.
             10 K2 PIC 9.
             10 K3 PIC 9.
             10 L  PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "113A122B123C211D223E" TO T
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K3 (IX) = 3 AND K1 (IX) = 1 AND K2 (IX) = 2
                   DISPLAY "FOUND " L (IX)
           END-SEARCH
           SEARCH ALL E AT END DISPLAY "NONE"
               WHEN K2 (IX) = 1 AND K1 (IX) = 2
                   DISPLAY "FOUND " L (IX)
           END-SEARCH
           STOP RUN.
