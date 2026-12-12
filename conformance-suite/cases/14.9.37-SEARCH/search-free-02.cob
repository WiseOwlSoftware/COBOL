*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_search_all_duplicate_keys
*> rules: [GR-14.9.37.4-7]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.37.4 GR7 — "If both conditions specified in General
      *> rule 5 are satisfied and there is more than one setting of the
      *> search index for which all conditions in the WHEN phrase are
      *> satisfied, the search operation is successful. The final
      *> setting of the search index is equal to one of them, but it is
      *> undefined which one."
      *> GR5 a) holds: the contents of WS-K are 01, 03, 03, 03, 09,
      *> which is the ascending order the ASCENDING phrase declares
      *> (§2023:13.18.38.4 GR3). Duplicates have to be compatible with §2023:14.9.37.4 GR5a,
      *> because GR7's own premise — more than one satisfying setting
      *> WHILE GR5 is satisfied — can arise no other way. GR5 b) holds
      *> vacuously: WS-KE is not subordinate to any OCCURS clause.
      *> Three settings (2, 3 and 4) satisfy WHEN WS-K = 03, so GR7 is
      *> the governing rule. Only what GR7 fixes is asserted:
      *>   G7=FOUND      the search IS successful (GR1a, not AT END);
      *>   G7-KEY-OK     the final setting satisfies the WHEN phrase;
      *>   G7-IX-IN-SET  it is one of the settings that do (2..4).
      *> WHICH of the three is undefined and is never printed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRA7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-KE OCCURS 5 TIMES
             ASCENDING KEY IS WS-K INDEXED BY KX.
             10 WS-K PIC 9(2).
       01 WS-N PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-K (1).
           MOVE 3 TO WS-K (2).
           MOVE 3 TO WS-K (3).
           MOVE 3 TO WS-K (4).
           MOVE 9 TO WS-K (5).
           SET KX TO 1.
           SEARCH ALL WS-KE
               AT END DISPLAY "G7=ATEND"
               WHEN WS-K(KX) = 3
                   SET WS-N TO KX
                   DISPLAY "G7=FOUND"
           END-SEARCH.
           IF WS-K(KX) = 3
               DISPLAY "G7-KEY-OK"
           ELSE
               DISPLAY "G7-KEY-BAD"
           END-IF.
           IF WS-N > 1 AND WS-N < 5
               DISPLAY "G7-IX-IN-SET"
           ELSE
               DISPLAY "G7-IX-OUT"
           END-IF.
           GOBACK.
END PROGRAM L1SRA7.
*>--- test
*> id: pb443-search-identifier-1-reference-modified
*> rules: [SR-14.9.37.3-1]
*> portable: unverified
*>---
*> kb/Work PB443 - ISO 14.9.37.3 SR1: "Identifier-1 shall not be reference-modified." identifier-1
*> names a TABLE and a character slice of one is not a table. Before PB443 the binder read only the
*> reference's BASE WORD, so the modifier was discarded unread and this compiled and ran as though
*> `SEARCH E` had been written - byte-identical output for a program the standard does not admit.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB443SR1.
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
           SEARCH E(1:3)
               AT END CONTINUE
               WHEN K (IX) = 03 CONTINUE
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-sending-is-key
*> rules: [SR-14.9.37.3-10]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR10: identifier-3 "shall be neither referenced in the KEY phrase of the OCCURS clause associated with
*> identifier-1 nor subscripted by the first index-name associated with identifier-1". K2 is a key of E, so
*> comparing K (IX) against it compares the table with itself. Written K2 (1) deliberately: the subscript is
*> not the search index, so this program isolates SR10's FIRST prohibition from its second.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLSENDINGISKEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K K2
               INDEXED BY IX.
             10 K  PIC 9(2).
             10 K2 PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX) = K2 (1)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-sending-uses-index
*> rules: [SR-14.9.37.3-10]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR10's SECOND prohibition: the sending operand shall not be "subscripted by the first index-name
*> associated with identifier-1". V is not a key, so only the index half of the rule is violated: the
*> operand moves with the probe instead of being compared against it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLSENDINGUSESINDE.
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
               WHEN K (IX) = V (IX)
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb443-search-all-condition-name-skips-preceding-key
*> rules: [SR-14.9.37.3-11]
*> portable: unverified
*>---
*> kb/Work PB443 - ISO 14.9.37.3 SR11: "When a data-name in the KEY phrase ... is referenced or when a
*> condition-name associated with a data-name in the KEY phrase ... is referenced, all preceding
*> data-names in that KEY phrase or their associated condition-names shall also be referenced." The KEY
*> phrase is ASCENDING K1 K2, so K1 is the more significant key (13.18.38.4 GR3) and a WHEN that names
*> only K2's condition-name skips it. The screen used to pick a level-88 by BASE WORD with the tie broken
*> by declaration order, ignoring the OF qualifier the condition BINDER honours, so it credited this WHEN
*> with referencing K1 and reported nothing; 8.4.2.2 Format 2 decides which 88 a reference names, and it
*> is now decided in the one place (ConditionBinder.ConditionOf).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB443CN11.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05  E OCCURS 4 TIMES
               ASCENDING KEY IS K1 K2 INDEXED BY IX.
               10  K1 PIC 99.
                   88  CN VALUE 03.
               10  K2 PIC 99.
                   88  CN VALUE 07.
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END CONTINUE
               WHEN CN OF K2 (IX) CONTINUE
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-skips-preceding-key
*> rules: [SR-14.9.37.3-11]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR11: "When a data-name in the KEY phrase ... is referenced ... all preceding data-names in that KEY
*> phrase or their associated condition-names shall also be referenced." The WHEN references K2 and not K,
*> and 13.18.38.4 GR3 makes the phrase's order its order of significance - a table ordered on (K, K2) is not
*> ordered on K2 alone, so a binary search on K2 may miss a present element entirely.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLSKIPSPRECEDINGK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K K2
               INDEXED BY IX.
             10 K  PIC 9(2).
             10 K2 PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K2 (IX) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-key-variable-length
*> rules: [SR-14.9.37.3-12]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR12: "Data-name-1, data-name-2, identifier-3, or identifier-4 shall not specify a variable-length group."
*> G is a variable-length group by 8.5.1.12.1 - "a group item whose data description has at least one
*> dynamic-length elementary item or dynamic-capacity table as a subordinate item". Rejected from 2014, the
*> first edition in which a DYNAMIC LENGTH item (13.18.19) can be declared at all; below it the declaration
*> is itself refused, so there is no edition at which this program is accepted.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLKEYVARIABLELENG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS G
               INDEXED BY IX.
             10 G.
                15 VD PIC X DYNAMIC LENGTH.
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN G (IX) = "a"
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-sending-variable-length
*> rules: [SR-14.9.37.3-12]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR12's identifier-3 arm, the twin of pb445-search-all-key-variable-length. VL is a variable-length group
*> by 8.5.1.12.1 (a subordinate DYNAMIC LENGTH elementary item, 13.18.19).
*>
*> NOTE for anyone re-witnessing this rule: an OCCURS DEPENDING group is NOT a variable-length group.
*> 8.5.1.12.1 names only "dynamic-length elementary item or dynamic-capacity table", and a dynamic-capacity
*> table is OCCURS DYNAMIC (13.18.38 Format 4), not OCCURS ... DEPENDING ON. PB445's own SR12 probe used an
*> ODO group and so measured no violation at all.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLSENDINGVARIABLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS K
               INDEXED BY IX.
             10 K  PIC X(3).
             10 V  PIC X(3).
       01 VL.
          05 VD PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX) = VL
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-zero-length-literal
*> rules: [SR-14.9.37.3-13]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR13: "Neither literal-1 nor literal-2 shall be zero-length literals." 3.178 defines a zero-length literal
*> as an "alphanumeric, boolean, or national literal that contains zero characters", and 8.3.3.1 makes
*> contiguous delimiters the spelling of one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLZEROLENGTHLITER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES
               ASCENDING KEY IS V
               INDEXED BY IX.
             10 K  PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN V (IX) = ""
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb443-search-identifier-1-no-indexed-phrase
*> rules: [SR-14.9.37.3-2]
*> portable: unverified
*>---
*> kb/Work PB443 - ISO 14.9.37.3 SR2, first sentence, the OTHER half: the OCCURS clause shall contain
*> an INDEXED phrase. NE is a table with no index, and 14.9.37.4 GR1 has the statement vary "the first
*> or only index associated with identifier-1", so there is nothing to vary. The old message miscited
*> itself as SR1 - the reference-modification rule - in BOTH binder arms.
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
           05  NE OCCURS 4 TIMES.
               10  NKK PIC 99.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1.
           SEARCH NE
               AT END CONTINUE
               WHEN NKK (1) = 03 CONTINUE
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb443-search-identifier-1-not-a-table
*> rules: [SR-14.9.37.3-2]
*> portable: unverified
*>---
*> kb/Work PB443 - ISO 14.9.37.3 SR2, first sentence: "The data description of identifier-1 shall
*> contain an OCCURS clause with an INDEXED phrase". PLAIN has no OCCURS clause. This verdict was
*> DECIDED before PB443 and then delivered as a BoundUnsupported, i.e. compiled into the program as a
*> run-time abort blaming WiseOwl COBOL for an unimplemented feature (4.2.2 paragraph 2 puts it here).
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
           SEARCH PLAIN
               AT END CONTINUE
               WHEN K (IX) = 03 CONTINUE
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb443-search-identifier-1-subscripted
*> rules: [SR-14.9.37.3-2]
*> portable: unverified
*>---
*> kb/Work PB443 - ISO 14.9.37.3 SR2, second sentence: identifier-1 "shall not be subscripted at the
*> level for which the SEARCH is applicable". The statement supplies that occurrence itself by varying
*> the table's first index (14.9.37.4 GR1), so a subscript there contradicts the statement. E lies
*> within no enclosing table, so SR3 requires none either.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB443SR2A.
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
           SEARCH E(IX)
               AT END CONTINUE
               WHEN K (IX) = 03 CONTINUE
           END-SEARCH.
           STOP RUN.
