*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb445-search-all-when-not-a-key
*> rules: [SR-14.9.37.3-8]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR8: data-name-1 and all repetitions of data-name-2 "shall be referenced in the KEY phrase in the OCCURS
*> clause associated with identifier-1". V is an element of E but is not in its KEY phrase, so the WHEN tests
*> a column the table is not ordered on and the ordered search has nothing to converge on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLWHENNOTAKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX.
             10 K  PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN V (IX) = "ccc"
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb5193-search-all-key-index-plus-cites-2002
*> rules: [SR-14.9.37.3-8]
*> portable: unverified
*>---
*> kb/Work PB5193 - the SEARCH ALL subscript refusal cites the rule of the edition compiled: §2002:14.8.34.2 SR6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5193KEYPLUS2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX JX.
             10 K  PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX + 1) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb5193-search-all-key-index-plus-cites-2014
*> rules: [SR-14.9.37.3-8]
*> portable: unverified
*>---
*> kb/Work PB5193 - the SEARCH ALL subscript refusal cites the rule of the edition compiled: §2014:14.9.34.2 SR6.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5193KEYPLUS2014.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX JX.
             10 K  PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX + 1) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-condition-name-index-plus
*> rules: [SR-14.9.37.3-9]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR9, last sentence: "The index-name subscript shall not be followed by a '+' or a '-'" - the same
*> prohibition SR8 states for a data-name, written again for a condition-name. Both arms are screened; only
*> fixing one of them is this repository's most reproducible defect shape.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLCONDITIONNAMEIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX.
             10 K  PIC 9(2).
                88 K-IS-FIVE VALUE 05.
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K-IS-FIVE (IX + 1)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-condition-name-multivalue
*> rules: [SR-14.9.37.3-9]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR9: "All referenced condition-names shall be defined as having only a single value." K-RANGE is a THRU
*> range, so the WHEN is an interval test rather than the key equality the ordered search is defined over.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLCONDITIONNAMEMU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX.
             10 K  PIC 9(2).
                88 K-RANGE VALUE 03 THRU 07.
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K-RANGE (IX)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-condition-name-not-key
*> rules: [SR-14.9.37.3-9]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR9: "The data-name associated with each condition-name shall be specified in the KEY phrase in the OCCURS
*> clause associated with identifier-1." V-IS-CCC is defined on V, which the KEY phrase does not name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLCONDITIONNAMENO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX.
             10 K  PIC 9(2).
             10 V  PIC X(3).
                88 V-IS-CCC VALUE "ccc".
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN V-IS-CCC (IX)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb5193-search-all-condition-index-plus-cites-2002
*> rules: [SR-14.9.37.3-9]
*> portable: unverified
*>---
*> kb/Work PB5193 - the SEARCH ALL subscript refusal cites the rule of the edition compiled: §2002:14.8.34.2 SR7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5193CONDPLUS2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX JX.
             10 K  PIC 9(2).
                88 K-IS-FIVE VALUE 05.
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K-IS-FIVE (IX + 1)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb5193-search-all-condition-index-plus-cites-2014
*> rules: [SR-14.9.37.3-9]
*> portable: unverified
*>---
*> kb/Work PB5193 - the SEARCH ALL subscript refusal cites the rule of the edition compiled: §2014:14.9.34.2 SR7.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5193CONDPLUS2014.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX JX.
             10 K  PIC 9(2).
                88 K-IS-FIVE VALUE 05.
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K-IS-FIVE (IX + 1)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
