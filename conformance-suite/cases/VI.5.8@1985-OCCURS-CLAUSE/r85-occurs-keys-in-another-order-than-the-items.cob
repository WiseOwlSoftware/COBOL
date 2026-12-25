      *>--- conformance-case
      *> id: r85-occurs-keys-in-another-order-than-the-items
      *> rules: [1985-GR-VI.5.8.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.5.8.4 GR4: "The data-names are listed in their
      *> descending order of significance."
      *> The KEY phrase lists K1, K2; the record describes K2 before
      *> K1. K1 is the more significant key, and the four elements
      *> ascend by it: 1 2 3 4. By K2 they do not: 3 4 1 2.
      *>   K1 = 1 AND K2 = 3 is element 1, V = A.
      *>   K1 = 4 AND K2 = 2 is element 4, V = D.
      *>   K1 = 3 AND K2 = 1 is element 3, V = C.
      *>   K1 = 2 AND K2 = 3 is no element: AT END.
      *> Fails if the significance follows the order of the items in
      *> the record: the search for K2 = 2 leaves the half that holds
      *> D.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCKORD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VAL PIC X(12) VALUE "31A42B13C24D".
       01  T REDEFINES T-VAL.
           05  E OCCURS 4 TIMES
                   ASCENDING KEY IS K1 K2
                   INDEXED BY IX.
               10  K2 PIC 9.
               10  K1 PIC 9.
               10  V  PIC X.
       01  W1 PIC 9.
       01  W2 PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO W1. MOVE 3 TO W2. PERFORM FIND-P.
           MOVE 4 TO W1. MOVE 2 TO W2. PERFORM FIND-P.
           MOVE 3 TO W1. MOVE 1 TO W2. PERFORM FIND-P.
           MOVE 2 TO W1. MOVE 3 TO W2. PERFORM FIND-P.
           STOP RUN.
       FIND-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K1 (IX) = W1 AND K2 (IX) = W2
                   DISPLAY "FOUND " V (IX)
           END-SEARCH.
