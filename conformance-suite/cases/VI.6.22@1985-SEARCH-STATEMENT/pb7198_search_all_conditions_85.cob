      *>--- conformance-case
      *> id: pb7198_search_all_conditions_85
      *> rules: [1985-FMT-VI.6.22.2, 2014-FMT-14.9.34.1,
      *>    2002-FMT-14.8.34.1, FMT-14.9.37.2]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> kb/Work PB7198: format 2 of the SEARCH statement
      *> (§1985:VI.6.22.2; the same in the later editions, as in
      *> §2023:14.9.37.2) joins the conditions of its WHEN phrase with
      *> AND, repeated, and writes each condition of the form
      *> data-name-1 IS EQUAL TO operand with IS and TO each present or
      *> left out, or data-name-1 IS = operand with IS present or left
      *> out. Each statement below writes three conditions joined by
      *> two ANDs.
      *> Rules (cite.py: OK): §1985:VI.6.22.4 GR6 "In format 2, the
      *> index-name that is used for the search operation is the first
      *> (or only) index-name specified in the INDEXED BY phrase in the
      *> OCCURS clause associated with identifier-1."; GR3 "In a format
      *> 2 SEARCH statement, the results of the SEARCH ALL operation are
      *> predictable only when" the table is ordered as its KEY IS
      *> phrase says and the keys in the WHEN phrase identify a unique
      *> element; GR4 "If any of the conditions specified in the WHEN
      *> phrase cannot be satisfied for any setting of the index within
      *> the permitted range, control is passed to imperative-statement-1
      *> of the AT END phrase".
      *> Table E of five elements, keys K1, K2, K3 ascending, with the
      *> value V: (1 1 1 A) (2 4 6 B) (2 5 7 C) (3 1 2 D) (3 2 9 E). The
      *> keys in order are ascending and each triple is unique.
      *> S1: K1 EQUAL 2 (IS and TO left out) AND K2 EQUAL TO 5 (IS left
      *> out) AND K3 IS = 7: the one element with those keys is the
      *> third, C. S2: K1 IS EQUAL 3 (TO left out) AND K2 IS EQUAL TO 2
      *> AND K3 = 9 (IS left out): the fifth, E. S3: K1 EQUAL TO 2 AND
      *> K2 IS EQUAL 4 AND K3 IS = 7: no element has keys 2, 4, 7, so
      *> AT END runs.
      *> How it can fail: a compiler that stops at the first AND,
      *> refuses a form with IS or TO left out, or finds element B or
      *> D for a partial match.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7198SA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TV PIC X(20) VALUE "111A246B257C312D329E".
       01  TBL REDEFINES TV.
           05  E OCCURS 5 ASCENDING KEY IS K1 K2 K3 INDEXED BY I.
               10  K1 PIC 9.
               10  K2 PIC 9.
               10  K3 PIC 9.
               10  V PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SEARCH ALL E
               AT END DISPLAY "S1 AT END"
               WHEN K1 (I) EQUAL 2 AND K2 (I) EQUAL TO 5
                   AND K3 (I) IS = 7
                   DISPLAY "S1 " V (I)
           END-SEARCH.
           SEARCH ALL E
               AT END DISPLAY "S2 AT END"
               WHEN K1 (I) IS EQUAL 3 AND K2 (I) IS EQUAL TO 2
                   AND K3 (I) = 9
                   DISPLAY "S2 " V (I)
           END-SEARCH.
           SEARCH ALL E
               AT END DISPLAY "S3 AT END"
               WHEN K1 (I) EQUAL TO 2 AND K2 (I) IS EQUAL 4
                   AND K3 (I) IS = 7
                   DISPLAY "S3 " V (I)
           END-SEARCH.
           STOP RUN.
