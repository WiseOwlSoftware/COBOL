      *>--- conformance-case
      *> id: pb7030_search_forms_85
      *> rules: [1985-FMT-VI.6.22.2, 1985-SR-VI.6.22.3-4, 2014-FMT-14.9.34.1,
      *>    2002-FMT-14.8.34.1, FMT-14.9.37.2, GR-14.9.37.4-1, 2002-GR-14.8.34.3-1, 2014-GR-14.9.34.3-1,
      *>    GR-14.9.37.4-4, 2002-GR-14.8.34.3-4, 2014-GR-14.9.34.3-4]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> §1985:VI.6.22.2 and §1985:VI.6.22.4 - SEARCH ALL (format 2)
      *> examines the elements of E, whose keys K1 then K2 ascend, for
      *> the WHEN condition and leaves the index at the element found;
      *> AT END runs when none satisfies it. Table: element 1 11A, 2
      *> 22B, 3 32C, 4 43D, 5 53E (K1, K2, V). LIM is 4.
      *> SA1 K1 (I) IS EQUAL TO 4 with AT END and END-SEARCH: D.
      *> SA2 the word AT omitted, EQUAL TO with IS omitted against an
      *> identifier, AND, and EQUAL with TO omitted: element 4 (4 and
      *> 3): D. SA3 two condition-names (K1-THREE, K2-TWO) joined by
      *> AND: C. SA4 IS = against the arithmetic expression LIM + 1:
      *> E. SA5 no element has K1 9, so AT END runs. SA6 NEXT SENTENCE
      *> for the found element 5: control passes to the next sentence
      *> with the index at 5: E. SA7 the AT END phrase omitted entirely,
      *> a found element 2 (K1 2, K2 2, = both forms): B.
      *> Format 1 (a serial search from the index value 1): SB1 AT END
      *> and the first element with V "C": C. SB2 END without AT and a V
      *> that no element has: AT END. SB3 two WHEN phrases, the first
      *> true for no element, the second for K1 4, with NEXT SENTENCE for
      *> the first (no END-SEARCH then, §1985:VI.6.22.3 SR5): the
      *> second's statement runs for element 4: D.
      *> §1985:VI.6.22.3 SR4 binds "In format 2" only: SB1 and SB3 are
      *> legal though V is not in the KEY IS phrase.
      *> SB4 NEXT SENTENCE as the action: control passes to the next
      *> sentence with the index at 2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7030V1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TV PIC X(15) VALUE "11A22B32C43D53E".
       01  TBL REDEFINES TV.
           05  E OCCURS 5 ASCENDING KEY IS K1 K2 INDEXED BY I.
               10  K1 PIC 9.
                   88  K1-THREE VALUE 3.
               10  K2 PIC 9.
                   88  K2-TWO VALUE 2.
               10  V PIC X.
       01  LIM PIC 9 VALUE 4.
       01  THR PIC 9 VALUE 3.
       01  VV PIC X.
       PROCEDURE DIVISION.
       P1.
           SEARCH ALL E
               AT END DISPLAY "SA1 AT END"
               WHEN K1 (I) IS EQUAL TO 4
                   DISPLAY "SA1 " V (I)
           END-SEARCH.
           SEARCH ALL E
               END DISPLAY "SA2 AT END"
               WHEN K1 (I) EQUAL TO LIM AND K2 (I) IS EQUAL 3
                   DISPLAY "SA2 " V (I)
           END-SEARCH.
           SEARCH ALL E
               WHEN K1-THREE (I) AND K2-TWO (I)
                   DISPLAY "SA3 " V (I)
           END-SEARCH.
           SEARCH ALL E
               WHEN K1 (I) IS = LIM + 1
                   DISPLAY "SA4 " V (I)
           END-SEARCH.
           SEARCH ALL E
               AT END DISPLAY "SA5 AT END"
               WHEN K1 (I) = 9
                   DISPLAY "SA5 FOUND"
           END-SEARCH.
           SEARCH ALL E WHEN K1 (I) = 5 NEXT SENTENCE.
           MOVE V (I) TO VV.
           DISPLAY "SA6 " VV.
           SEARCH ALL E
               WHEN K1 (I) = 2 AND K2 (I) IS EQUAL TO 2
                   DISPLAY "SA7 " V (I).
           SEARCH ALL E
               WHEN K1 (I) = 4 AND K2 (I) = THR
                   DISPLAY "SA8 " V (I)
           END-SEARCH.
           SEARCH ALL E
               WHEN K1 (I) = 5 AND K2 (I) = LIM - 1
                   DISPLAY "SA9 " V (I)
           END-SEARCH.
           SET I TO 1.
           SEARCH E
               AT END DISPLAY "SB1 AT END"
               WHEN V (I) = "C"
                   DISPLAY "SB1 " V (I)
           END-SEARCH.
           SET I TO 1.
           SEARCH E
               END DISPLAY "SB2 AT END"
               WHEN V (I) = "Z"
                   DISPLAY "SB2 FOUND"
           END-SEARCH.
           SET I TO 1.
           SEARCH E
               WHEN V (I) = "Z" NEXT SENTENCE
               WHEN K1 (I) = 4 DISPLAY "SB3 " V (I).
           SET I TO 1.
           SEARCH E WHEN K1 (I) = 2 NEXT SENTENCE.
           MOVE V (I) TO VV.
           DISPLAY "SB4 " VV.
           STOP RUN.
