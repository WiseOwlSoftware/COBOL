*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3365_search_nested_dynamic_property
*> rules: [SR-14.9.37.3-2, SR-14.9.37.3-3, GR-14.9.37.4-1]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB3365 (review R2-1) - the enclosing occurrence of a dynamic-capacity table is named ONLY in the WHEN
      *> phrase (14.9.37.4 GR1: "The subscript that is used to determine the occurrence of each superordinate table to
      *> search is specified by the user in the WHEN phrases"), and the subscript is an OBJECT PROPERTY reference
      *> (8.4.3.9.4 GR1: a sending property is the value its get method returns). The search is bounded by the current
      *> capacity (8.5.1.9.1) of the occurrence the property names, so the property is read BEFORE the bound is.
      *>   E(3) holds P Q R S (capacity 4)     E(1) holds A B (capacity 2)     EQ(3) holds A B C D, EQ(1) holds A B
      *> The property OC of an object holds the occurrence number the object was given (SET), so the two objects name
      *> E(3) and E(1) and the answer is derived from the capacities alone.
      *> Expected (derived from the capacities, never from a run):
      *>   P1 bare SEARCH EP, object O3 (OC = 3), WHEN "S": found at index 4. A bound read from an unfetched property
      *>      would end the search (or fail) before the fourth occurrence.
      *>   P2 the same statement executed again with O1 (OC = 1) in a loop, WHEN "S": E(1) has capacity 2, AT END.
      *>      Reading the previous execution's property value would still search E(3) and find "S".
      *>   P3 SEARCH ALL over the ascending key EQ with O3, WHEN "D": found at index 4.
      *>   P3 again with O1, WHEN "D": AT END (capacity 2).
      *>   P4 the property is the argument of an intrinsic function inside the subscript, object O3, WHEN "S": found at
      *>      index 4 (the argument's get is ordered ahead of the function by 8.4.3.2.4 GR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3365NESTPRP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3365OCC
           PROPERTY OC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O3 USAGE OBJECT REFERENCE PB3365OCC.
       01 O1 USAGE OBJECT REFERENCE PB3365OCC.
       01 S USAGE OBJECT REFERENCE PB3365OCC.
       01 BR.
          05 E OCCURS 3.
             10 EP PIC X OCCURS DYNAMIC CAPACITY IN ECAP INDEXED BY EX.
             10 EQ PIC X OCCURS DYNAMIC CAPACITY IN QCAP
                ASCENDING KEY IS EQ INDEXED BY QX.
       01 K PIC 9.
       01 T PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           INVOKE PB3365OCC "NEW" RETURNING O3
           INVOKE PB3365OCC "NEW" RETURNING O1
           MOVE 3 TO OC OF O3
           MOVE 1 TO OC OF O1
           MOVE "A" TO EP(1, 1)
           MOVE "B" TO EP(1, 2)
           MOVE "P" TO EP(3, 1)
           MOVE "Q" TO EP(3, 2)
           MOVE "R" TO EP(3, 3)
           MOVE "S" TO EP(3, 4)
           MOVE "A" TO EQ(1, 1)
           MOVE "B" TO EQ(1, 2)
           MOVE "A" TO EQ(3, 1)
           MOVE "B" TO EQ(3, 2)
           MOVE "C" TO EQ(3, 3)
           MOVE "D" TO EQ(3, 4)
           SET S TO O3
           SET EX TO 1
           SEARCH EP
               AT END DISPLAY "P1 END"
               WHEN EP(OC OF S, EX) = "S"
                   SET K TO EX
                   DISPLAY "P1 FOUND " K
           END-SEARCH
           PERFORM VARYING T FROM 1 BY 1 UNTIL T > 2
               IF T = 1
                   SET S TO O3
               ELSE
                   SET S TO O1
               END-IF
               SET EX TO 1
               SEARCH EP
                   AT END DISPLAY "P2 END T=" T
                   WHEN EP(OC OF S, EX) = "S"
                       SET K TO EX
                       DISPLAY "P2 FOUND " K " T=" T
               END-SEARCH
           END-PERFORM
           PERFORM VARYING T FROM 1 BY 1 UNTIL T > 2
               IF T = 1
                   SET S TO O3
               ELSE
                   SET S TO O1
               END-IF
               SEARCH ALL EQ
                   AT END DISPLAY "P3 END T=" T
                   WHEN EQ(OC OF S, QX) = "D"
                       SET K TO QX
                       DISPLAY "P3 FOUND " K " T=" T
               END-SEARCH
           END-PERFORM
           SET S TO O3
           SET EX TO 1
           SEARCH EP
               AT END DISPLAY "P4 END"
               WHEN EP(FUNCTION INTEGER(OC OF S), EX) = "S"
                   SET K TO EX
                   DISPLAY "P4 FOUND " K
           END-SEARCH
           GOBACK.
       END PROGRAM PB3365NESTPRP.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3365OCC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-OC PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       METHOD-ID. GET PROPERTY OC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-P PIC 9.
       PROCEDURE DIVISION RETURNING LK-P.
       GET-P.
           MOVE W-OC TO LK-P.
           GOBACK.
       END METHOD.
       METHOD-ID. SET PROPERTY OC.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-P PIC 9.
       PROCEDURE DIVISION USING LK-P.
       SET-P.
           MOVE LK-P TO W-OC.
           GOBACK.
       END METHOD.
       END OBJECT.
       END CLASS PB3365OCC.
*>--- test
*> id: pb3365_search_nested_dynamic_table
*> rules: [SR-14.9.37.3-2, SR-14.9.37.3-3, GR-14.9.37.4-1]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3365 - SEARCH and SEARCH ALL of a dynamic-capacity table (OCCURS DYNAMIC) that lies INSIDE another
      *> table. ISO 8.5.1.9.1: "The number of occurrences allocated at a particular time is referred to as the
      *> current capacity of the table", and 8.5.1.9.2 makes a sending reference "the same as for a fixed-capacity
      *> table whose number of occurrences is the current capacity of the table". Each occurrence of the enclosing
      *> table E therefore holds a capacity of its own, and the search is bounded by the capacity of the ONE occurrence
      *> it searches (14.9.37.4 GR1: the search varies the index "associated with identifier-1" over that table):
      *>   E(1) has capacity 3 (A B C)       E(2) has capacity 1 (X)       E(3) has capacity 4 (P Q R S)
      *> The occurrence is named either on identifier-1 (14.9.37.3 SR2 bans only the SEARCHED level's subscript, so
      *> the enclosing one may be written) or - the spelling 14.9.37.4 GR1 puts first - "specified by the user in the
      *> WHEN phrases"; SR3 keeps identifier-1 "contained within one or more other tables, for which the subscripting
      *> is still required". Both spellings give the same answer, asserted below. kb/Work PB4609: accept is 2023, since the
      *> subscripted spelling (SEARCH EP(I), SR2 and SR3) is a COBOL-2023 permission (construct
      *> search-identifier-1-enclosing-subscript-2023); the bare spelling is legal at every edition (pb3365_search_nested_dynamic_property).
      *> Expected (derived from the capacities, never from a run):
      *>   S1  SEARCH EP(1) VARYING J, WHEN = "C": found at index 3; J, a data item, is incremented once per step
      *>       the index takes (14.9.37.4 GR3 b), starting at 0, so 2 steps -> J = 2.
      *>   S2  the same occurrence, bare identifier-1: found at 3.
      *>   S3  E(3), WHEN = "S": found at 4. A bound taken from E(1)'s capacity (3) would end the search first.
      *>   S4  E(2), WHEN = "C": AT END - capacity 1, only "X" is searched.
      *>   S5  E(2), WHEN = SPACE: AT END. Occurrence 2 of E(2) does not exist, so a bound beyond its capacity would
      *>       read an occurrence the table does not hold.
      *>   S6  SEARCH ALL over the ascending key EQ, E(3) = A B C D, WHEN = "D": found at 4.
      *>   S7  SEARCH ALL, E(2) = A B, WHEN = "D": AT END (capacity 2).
      *>   S8  the WHEN body moves the enclosing subscript I: the search ends at the satisfied WHEN, and the next
      *>       statement searches the table I now names.
      *>   S9  the enclosing occurrence is a FUNCTION result written only in the WHEN phrase, inside a loop (the value
      *>       is evaluated afresh for each execution of the statement - 8.4.3.2.4 GR1): T = 3 searches E(3) and finds
      *>       "S" at 4; T = 1 then searches E(1), capacity 3, and ends. A bound read before the function was evaluated
      *>       (or kept from the previous execution) would fail the first and misbound the second.
      *>   S10 the same through SEARCH ALL over EQ: T = 3 finds "D" at 4; T = 2 searches E(2), capacity 2, and ends.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3365NESTDYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BR.
          05 E OCCURS 3.
             10 EP PIC X OCCURS DYNAMIC CAPACITY IN ECAP INDEXED BY EX.
             10 EQ PIC X OCCURS DYNAMIC CAPACITY IN QCAP
                ASCENDING KEY IS EQ INDEXED BY QX.
       01 I PIC 9.
       01 J PIC 9 VALUE 0.
       01 K PIC 9.
       01 T PIC S9 SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "A" TO EP(1, 1)
           MOVE "B" TO EP(1, 2)
           MOVE "C" TO EP(1, 3)
           MOVE "X" TO EP(2, 1)
           MOVE "P" TO EP(3, 1)
           MOVE "Q" TO EP(3, 2)
           MOVE "R" TO EP(3, 3)
           MOVE "S" TO EP(3, 4)
           MOVE "A" TO EQ(2, 1)
           MOVE "B" TO EQ(2, 2)
           MOVE "A" TO EQ(3, 1)
           MOVE "B" TO EQ(3, 2)
           MOVE "C" TO EQ(3, 3)
           MOVE "D" TO EQ(3, 4)
           MOVE 1 TO I
           SET EX TO 1
           SEARCH EP(I) VARYING J
               AT END DISPLAY "S1 END"
               WHEN EP(I, EX) = "C"
                   SET K TO EX
                   DISPLAY "S1 FOUND " K " J=" J
           END-SEARCH
           SET EX TO 1
           SEARCH EP
               AT END DISPLAY "S2 END"
               WHEN EP(I, EX) = "C"
                   SET K TO EX
                   DISPLAY "S2 FOUND " K
           END-SEARCH
           MOVE 3 TO I
           SET EX TO 1
           SEARCH EP
               AT END DISPLAY "S3 END"
               WHEN EP(I, EX) = "S"
                   SET K TO EX
                   DISPLAY "S3 FOUND " K
           END-SEARCH
           MOVE 2 TO I
           SET EX TO 1
           SEARCH EP(I)
               AT END DISPLAY "S4 END"
               WHEN EP(I, EX) = "C"
                   SET K TO EX
                   DISPLAY "S4 FOUND " K
           END-SEARCH
           SET EX TO 1
           SEARCH EP
               AT END DISPLAY "S5 END"
               WHEN EP(I, EX) = SPACE
                   SET K TO EX
                   DISPLAY "S5 FOUND " K
           END-SEARCH
           MOVE 3 TO I
           SEARCH ALL EQ
               AT END DISPLAY "S6 END"
               WHEN EQ(I, QX) = "D"
                   SET K TO QX
                   DISPLAY "S6 FOUND " K
           END-SEARCH
           MOVE 2 TO I
           SEARCH ALL EQ(I)
               AT END DISPLAY "S7 END"
               WHEN EQ(I, QX) = "D"
                   SET K TO QX
                   DISPLAY "S7 FOUND " K
           END-SEARCH
           MOVE 1 TO I
           SET EX TO 1
           SEARCH EP(I)
               AT END DISPLAY "S8 END"
               WHEN EP(I, EX) = "B"
                   MOVE 3 TO I
                   DISPLAY "S8 FOUND"
           END-SEARCH
           SET EX TO 1
           SEARCH EP(I)
               AT END DISPLAY "S8 END3"
               WHEN EP(I, EX) = "R"
                   SET K TO EX
                   DISPLAY "S8 FOUND3 " K
           END-SEARCH
           PERFORM VARYING T FROM 3 BY -2 UNTIL T < 1
               SET EX TO 1
               SEARCH EP
                   AT END DISPLAY "S9 END T=" T
                   WHEN EP(FUNCTION INTEGER(T), EX) = "S"
                       SET K TO EX
                       DISPLAY "S9 FOUND " K " T=" T
               END-SEARCH
           END-PERFORM
           PERFORM VARYING T FROM 3 BY -1 UNTIL T < 2
               SEARCH ALL EQ
                   AT END DISPLAY "S10 END T=" T
                   WHEN EQ(FUNCTION INTEGER(T), QX) = "D"
                       SET K TO QX
                       DISPLAY "S10 FOUND " K " T=" T
               END-SEARCH
           END-PERFORM
           GOBACK.
END PROGRAM PB3365NESTDYN.
*>--- test
*> id: pb3365-search-nested-dynamic-no-occurrence
*> rules: [SR-14.9.37.3-3, GR-14.9.37.4-1]
*> portable: unverified
*>---
      *> kb/Work PB3365 - a dynamic-capacity table inside another table is bounded by the current capacity (ISO
      *> 8.5.1.9.1) of ONE occurrence, and that occurrence is named "in the WHEN phrases" (14.9.37.4 GR1) or on
      *> identifier-1 (14.9.37.3 SR2 permits the enclosing subscripts there). This SEARCH names it in neither: identifier-1
      *> is bare and its only WHEN phrase references no element of EP, so there is no occurrence whose capacity could
      *> bound the scan. (A fixed or occurs-depending table has one bound for every occurrence of its enclosing tables,
      *> which is why the same shape over such a table is legal.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3365NOOCC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BR.
          05 E OCCURS 3.
             10 EP PIC X OCCURS DYNAMIC CAPACITY IN ECAP INDEXED BY EX.
       01 J PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH EP
               AT END DISPLAY "END"
               WHEN J = 5 DISPLAY "FOUND"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb444-search-all-end-search-next-sentence
*> rules: [SR-14.9.37.3-4]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.37.3 SR4 (ALL FORMATS): "If the END-SEARCH phrase is specified, the NEXT SENTENCE phrase
*> shall not be specified." Format 2 arm - the SECOND arm of the same rule (both formats reach one check, so
*> they cannot disagree). Every edition refuses. COBOL2409 (kb/Work PB444).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB444ESNS2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K INDEXED BY IX.
              10 K PIC 9(2).
       PROCEDURE DIVISION.
           SEARCH ALL E AT END DISPLAY "NONE"
              WHEN K (IX) = 03 NEXT SENTENCE
           END-SEARCH
           DISPLAY "TAIL".
           STOP RUN.
*>--- test
*> id: pb444-search-end-search-next-sentence
*> rules: [SR-14.9.37.3-4]
*> portable: unverified
*>---
*> ISO 1989:2023 §2023:14.9.37.3 SR4 (ALL FORMATS): "If the END-SEARCH phrase is specified, the NEXT SENTENCE phrase
*> shall not be specified." Format 1 arm. The pair used to compile and be given a MEANING - NEXT SENTENCE jumped
*> past END-SEARCH to the separator period - with no diagnostic below 2023 and only the unrelated archaic-feature
*> warning at 2023. Every edition refuses: the rule is unchanged since 1985. COBOL2409 (kb/Work PB444).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB444ESNS1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K INDEXED BY IX.
              10 K PIC 9(2).
       PROCEDURE DIVISION.
           SET IX TO 1
           SEARCH E AT END DISPLAY "NONE"
              WHEN K (IX) = 03 NEXT SENTENCE
           END-SEARCH
           DISPLAY "TAIL".
           STOP RUN.
*>--- test
*> id: pb6488-s2-end-search-2002
*> rules: [SR-14.9.37.3-4]
*> portable: unverified
*>---
*> PB6488 S2: the 2002 counterpart of pb444-search-all-end-search-next-sentence, the same program. At --std 2002 the message cites this
*> edition's own clause (checked with cite.py --check in §2002), never the §2023 one.
*> ISO 1989:2023 §2023:14.9.37.3 SR4 (ALL FORMATS): "If the END-SEARCH phrase is specified, the NEXT SENTENCE phrase
*> shall not be specified." Format 2 arm - the SECOND arm of the same rule (both formats reach one check, so
*> they cannot disagree). Every edition refuses. COBOL2409 (kb/Work PB444).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P6488S2ENDSEARCH2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T.
           05 E OCCURS 5 ASCENDING KEY K INDEXED BY IX.
              10 K PIC 9(2).
       PROCEDURE DIVISION.
           SEARCH ALL E AT END DISPLAY "NONE"
              WHEN K (IX) = 03 NEXT SENTENCE
           END-SEARCH
           DISPLAY "TAIL".
           STOP RUN.
*>--- test
*> id: pb211-search-varying-noninteger
*> rules: [SR-14.9.37.3-5]
*> portable: unverified
*>---
      *> ISO 14.9.37.3 SR5: "Identifier-2 shall reference a data item whose
      *> usage is index or a data item that is an integer." PIC 9(2)V9 is
      *> neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB211N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       01 V PIC 9(2)V9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1.
           SEARCH E VARYING V AT END DISPLAY "NONE"
               WHEN K (IX) = 2 DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb211-search-varying-self-subscript
*> rules: [SR-14.9.37.3-5]
*> portable: unverified
*>---
      *> ISO 14.9.37.3 SR5, second sentence: identifier-2 "shall not be
      *> subscripted by the first or only index-name specified in the INDEXED
      *> phrase" of identifier-1. K (IX) moves with every step of the scan.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB211N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 INDEXED BY IX.
             10 K PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1.
           SEARCH E VARYING K (IX) AT END DISPLAY "NONE"
               WHEN K (IX) = 2 DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-no-key-phrase
*> rules: [SR-14.9.37.3-7]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR7: "The OCCURS clause associated with identifier-1 shall contain the KEY phrase." E's OCCURS clause
*> declares INDEXED BY but no ASCENDING/DESCENDING KEY, so the statement has no key to compare and the
*> 14.9.37.4 GR5 a) sequencing precondition the form rests on cannot even be stated. The serial SEARCH
*> (Format 1) is the form that needs no KEY phrase; its WHEN takes any conditional expression (SR6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLNOKEYPHRASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 5 TIMES INDEXED BY IX.
             10 K  PIC 9(2).
             10 V  PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           SEARCH ALL E
               AT END DISPLAY "NONE"
               WHEN K (IX) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445_search_all_format2_legal
*> rules: [SR-14.9.37.3-7, SR-14.9.37.3-8, SR-14.9.37.3-9, SR-14.9.37.3-10, SR-14.9.37.3-11, SR-14.9.37.3-13]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work PB445 - the LEGAL Format-2 SEARCH ALL shapes (ISO 1989:2023 14.9.37.2 Format 2 and
      *> 14.9.37.3 SR7-SR13). The companion to the fourteen pb445-* negatives: every operand form the
      *> printed general format admits, so the SR7-SR13 screens cannot be tightened into rejecting
      *> conforming source without this program going red.
      *>
      *> A. literal-1            WHEN K1 (IX1) = 05
      *> B. identifier-3         WHEN K1 (IX1) = BASE           (BASE is neither a key nor IX1-subscripted)
      *> C. arithmetic-expr-1    WHEN K1 (IX1) = BASE + 4
      *> D. a QUALIFIED key      WHEN K1 OF E1 (IX1) = 09       (SR8 is about the item, not the spelling)
      *> E. the AND repetition   WHEN KA (IX2) = 03 AND KB (IX2) = 02
      *> F. condition-name-1     WHEN KA-IS-3 (IX2) AND KB (IX2) = 01
      *>                         (single-valued, on a key, and SR11 satisfied because the condition-name's
      *>                          own data-name KA is the key that precedes KB)
      *> G. the AT END path      WHEN K1 (IX1) = 04             (no such key value)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLLEGAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1.
          05 E1 OCCURS 5 TIMES
               ASCENDING KEY IS K1
               INDEXED BY IX1.
             10 K1 PIC 9(2).
             10 V1 PIC X(3).
       01 T2.
          05 E2 OCCURS 4 TIMES
               ASCENDING KEY IS KA KB
               INDEXED BY IX2.
             10 KA PIC 9(2).
                88 KA-IS-3 VALUE 03.
             10 KB PIC 9(2).
             10 V2 PIC X(3).
       01 R    PIC 9.
       01 BASE PIC 9(2) VALUE 03.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "01aaa" TO E1 (1).
           MOVE "03bbb" TO E1 (2).
           MOVE "05ccc" TO E1 (3).
           MOVE "07ddd" TO E1 (4).
           MOVE "09eee" TO E1 (5).
           MOVE "0101pqr" TO E2 (1).
           MOVE "0301stu" TO E2 (2).
           MOVE "0302vwx" TO E2 (3).
           MOVE "0501yza" TO E2 (4).
           SEARCH ALL E1
               AT END DISPLAY "A NONE"
               WHEN K1 (IX1) = 05
                   SET R TO IX1
                   DISPLAY "A " R " " V1 (IX1)
           END-SEARCH.
           SEARCH ALL E1
               AT END DISPLAY "B NONE"
               WHEN K1 (IX1) = BASE
                   SET R TO IX1
                   DISPLAY "B " R " " V1 (IX1)
           END-SEARCH.
           SEARCH ALL E1
               AT END DISPLAY "C NONE"
               WHEN K1 (IX1) = BASE + 4
                   SET R TO IX1
                   DISPLAY "C " R " " V1 (IX1)
           END-SEARCH.
           SEARCH ALL E1
               AT END DISPLAY "D NONE"
               WHEN K1 OF E1 (IX1) = 09
                   SET R TO IX1
                   DISPLAY "D " R " " V1 (IX1)
           END-SEARCH.
           SEARCH ALL E2
               AT END DISPLAY "E NONE"
               WHEN KA (IX2) = 03 AND KB (IX2) = 02
                   SET R TO IX2
                   DISPLAY "E " R " " V2 (IX2)
           END-SEARCH.
           SEARCH ALL E2
               AT END DISPLAY "F NONE"
               WHEN KA-IS-3 (IX2) AND KB (IX2) = 01
                   SET R TO IX2
                   DISPLAY "F " R " " V2 (IX2)
           END-SEARCH.
           SEARCH ALL E1
               AT END DISPLAY "G NONE"
               WHEN K1 (IX1) = 04
                   DISPLAY "G HIT"
           END-SEARCH.
           GOBACK.
END PROGRAM PB445SEARCHALLLEGAL.
*>--- test
*> id: pb445-search-all-when-index-plus
*> rules: [SR-14.9.37.3-8]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR8, last sentence: "The index-name subscript shall not be followed by a '+' or a '-'." K (IX + 1) tests
*> the occurrence AFTER the one the search index names, so the index the statement leaves behind on success
*> is not the occurrence that satisfied the condition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLWHENINDEXPLUS.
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
               WHEN K (IX + 1) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
*>--- test
*> id: pb445-search-all-when-literal-subscript
*> rules: [SR-14.9.37.3-8]
*> portable: unverified
*>---
*> kb/Work PB445 - SEARCH ALL Format 2 (ISO 1989:2023 14.9.37.3 SR7-SR13). Before this item all seven of
*> those syntax rules were unenforced: the binder read the table's index names and occurrence count and
*> nothing key-related, and bound each WHEN through the general condition binder as one opaque expression,
*> so neither the ordered key list nor the WHEN's decomposed operands existed for a rule to be written
*> against. Each of these programs compiled clean and RAN, at every --std.
*>
*> SR8: data-name-1 "shall be subscripted by the first index-name associated with identifier-1". K (1) names
*> occurrence ONE for every probe, so the condition does not vary with the search and the statement either
*> matches every occurrence or none.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB445SEARCHALLWHENLITERALSUBS.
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
               WHEN K (1) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
