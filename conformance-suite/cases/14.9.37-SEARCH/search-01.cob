      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_search_no_at_end_no_checking
      *> rules: [GR-14.9.37.4-1]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.37.4 GR1b 3 — "If the AT END phrase is not
      *> specified and neither exception condition was raised because
      *> the checking for those exception conditions was not enabled,
      *> control is transferred to the end of the SEARCH statement."
      *> §2023:14.6.13.1.1: "By default, checking is not enabled for any
      *> exception condition", and this program contains no TURN
      *> directive and no declaratives, so no applicable exception
      *> processing statement exists and GR1b2 cannot apply either.
      *> Both unsuccessful shapes GR4 defines are run with no AT END
      *> phrase, and each is followed by a DISPLAY that can only be
      *> reached if control was transferred to the end of the SEARCH:
      *>   A1 — a valid initial index whose scan exhausts the table
      *>        (the EC-RANGE-SEARCH-NO-MATCH shape);
      *>   A2 — an initial index of zero, which GR4 calls unsuccessful
      *>        before any comparison (the EC-RANGE-SEARCH-INDEX
      *>        shape). §2023:13.18.38.4 GR2 guarantees an index accepts at
      *>        least occurrence (1 - 5), so SET IX TO 0 is legal here.
      *> The L23-EC line pins the OTHER conjunct of GR1b3's premise,
      *> that neither condition was RAISED. §2023:14.6.13.1.1: "if checking
      *> for an exception that occurs is not enabled, no exception
      *> condition is raised", so the last exception status still
      *> indicates that no exception condition exists and §2023:15.33.3
      *> rule 1 returns 31 alphanumeric spaces. Without that line a
      *> compiler that wrongly enabled EC-RANGE checking by default
      *> would print exactly the same output: both conditions are
      *> nonfatal (Table 13) and no declarative exists, so control
      *> would still reach the end of the SEARCH — green for a reason
      *> that is not GR1b3.
      *> The final line proves the run unit continued past both.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRNC23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-E (1).
           MOVE 2 TO WS-E (2).
           MOVE 3 TO WS-E (3).
           MOVE 4 TO WS-E (4).
           MOVE 5 TO WS-E (5).
           SET IX TO 1.
           SEARCH WS-E
               WHEN WS-E(IX) = 8
                   DISPLAY "A1=FOUND"
           END-SEARCH.
           DISPLAY "A1-AFTER".
           SET IX TO 0.
           SEARCH WS-E
               WHEN WS-E(IX) = 1
                   DISPLAY "A2=FOUND"
           END-SEARCH.
           DISPLAY "A2-AFTER".
           DISPLAY "L23-EC[" FUNCTION EXCEPTION-STATUS "]".
           DISPLAY "L23-DONE".
           GOBACK.
       END PROGRAM L1SRNC23.
      *>--- test
      *> id: l1_search_when_comparison_rules
      *> rules: [GR-14.9.37.4-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.37.4 GR2 — "The comparison associated with each WHEN
      *> phrase is executed in accordance with the rules specified for
      *> conditional expressions." GR2 is an ALL FORMATS rule, so both
      *> formats are exercised, and the legs are chosen so that only a
      *> §2023:8.8.4-conformant comparison lands on the printed occurrence.
      *> N1  §2023:8.8.4.2.4 — numeric comparison is algebraic "regardless of
      *>     the manner in which their usage is described" and the
      *>     literal's digit count "is not significant": a BINARY
      *>     S9(4) holding 0001 equals the literal 1 (occurrence 2).
      *> A1  §2023:8.8.4.2.7 GR2 — unequal-length alphanumeric comparison
      *>     extends the shorter operand on the right with spaces, so
      *>     X(5) "ZZ   " equals the 2-character literal (occurrence 2).
      *> K1  the Format-2 WHEN, relation form (occurrence 3).
      *> K2  the Format-2 WHEN, condition-name form (occurrence 3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRCMP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T1.
          05 WS-E OCCURS 4 TIMES INDEXED BY IX.
             10 WS-NB PIC S9(4) USAGE BINARY.
             10 WS-A PIC X(5).
       01 WS-T2.
          05 WS-KE OCCURS 5 TIMES
             ASCENDING KEY IS WS-K INDEXED BY KX.
             10 WS-K PIC 9(2).
                88 WS-K-IS-FIVE VALUE 5.
       01 WS-R PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 7 TO WS-NB (1).
           MOVE 1 TO WS-NB (2).
           MOVE 42 TO WS-NB (3).
           MOVE 3 TO WS-NB (4).
           MOVE "AB" TO WS-A (1).
           MOVE "ZZ" TO WS-A (2).
           MOVE "QQ" TO WS-A (3).
           MOVE "MM" TO WS-A (4).
           MOVE 1 TO WS-K (1).
           MOVE 3 TO WS-K (2).
           MOVE 5 TO WS-K (3).
           MOVE 7 TO WS-K (4).
           MOVE 9 TO WS-K (5).
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "N1=ATEND"
               WHEN WS-NB(IX) = 1
                   SET WS-R TO IX
                   DISPLAY "N1=" WS-R
           END-SEARCH.
           SET IX TO 1.
           SEARCH WS-E
               AT END DISPLAY "A1=ATEND"
               WHEN WS-A(IX) = "ZZ"
                   SET WS-R TO IX
                   DISPLAY "A1=" WS-R
           END-SEARCH.
           SET KX TO 1.
           SEARCH ALL WS-KE
               AT END DISPLAY "K1=ATEND"
               WHEN WS-K(KX) = 5
                   SET WS-R TO KX
                   DISPLAY "K1=" WS-R
           END-SEARCH.
           SET KX TO 1.
           SEARCH ALL WS-KE
               AT END DISPLAY "K2=ATEND"
               WHEN WS-K-IS-FIVE (KX)
                   SET WS-R TO KX
                   DISPLAY "K2=" WS-R
           END-SEARCH.
           GOBACK.
       END PROGRAM L1SRCMP.
      *>--- test
      *> id: l1_search_index_default
      *> rules: [GR-14.9.37.4-3]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.37.4 GR3a — "If the VARYING phrase is not
      *> specified, the search index is the index referenced by the
      *> first (or only) index-name specified in the INDEXED phrase in
      *> the OCCURS clause associated with identifier-1", together with
      *> GR3's closing sentence: "Only the data item and indexes
      *> indicated are varied by the search operation. All other indexes
      *> associated with identifier-1 are unchanged by the search
      *> operation."
      *> The table is INDEXED BY IX1 IX2 IX3 and holds 1..5. IX1 starts
      *> at 1, IX2 at 5, IX3 at 3, and no VARYING phrase is written.
      *> GR3a makes IX1 the search index; GR4 scans serially from 1 and
      *> occurrence 4 satisfies the WHEN, so GR1a leaves IX1 at 4. IX2
      *> and IX3 are untouched. The legs are distinguishable: had IX2
      *> been the search index the scan would have started at
      *> occurrence 5 (value 5, not 4) and run off the end to AT END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRIDX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 5 TIMES INDEXED BY IX1 IX2 IX3.
       01 WS-A PIC 9 VALUE 0.
       01 WS-B PIC 9 VALUE 0.
       01 WS-C PIC 9 VALUE 0.
       01  WS-A-E PIC X.
       01  WS-B-E PIC X.
       01  WS-C-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-E (1).
           MOVE 2 TO WS-E (2).
           MOVE 3 TO WS-E (3).
           MOVE 4 TO WS-E (4).
           MOVE 5 TO WS-E (5).
           SET IX1 TO 1.
           SET IX2 TO 5.
           SET IX3 TO 3.
           SEARCH WS-E
               AT END DISPLAY "G3=ATEND"
               WHEN WS-E(IX1) = 4
                   SET WS-A TO IX1
                   DISPLAY "G3=FOUND"
           END-SEARCH.
           SET WS-B TO IX2.
           SET WS-C TO IX3.
           MOVE WS-A TO WS-A-E
           DISPLAY "G3-IX1=" WS-A-E.
           MOVE WS-B TO WS-B-E
           DISPLAY "G3-IX2=" WS-B-E.
           MOVE WS-C TO WS-C-E
           DISPLAY "G3-IX3=" WS-C-E.
           EXIT PROGRAM.
       END PROGRAM L1SRIDX.
      *>--- test
      *> id: l1_search_varying_index_data_item
      *> rules: [GR-14.9.37.4-3]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.37.4 GR3b 1 — "If identifier-2 references an index
      *> data item, that data item is incremented by the same amount as,
      *> and at the same time as, the search index."
      *> GR4 increments the search index by ONE OCCURRENCE NUMBER per
      *> unsuccessful pass, so "the same amount" is one occurrence
      *> number per pass. §2023:13.18.60.4 GR10 (USAGE) fixes the only
      *> portable reading of an index data item's content: it "contains
      *> a value that shall correspond to an occurrence number", the
      *> stored representation being implementor-defined — so the item
      *> is seeded and read back through an index-name (§2023:14.9.39.4 GR2
      *> b) and c)), never displayed directly.
      *> Leg A: index data item at occurrence 2, search index at 1,
      *>        match at occurrence 4 = THREE passes -> 2 + 3 = 5.
      *> Leg B: index data item at occurrence 1, search index at 3,
      *>        match at occurrence 4 = ONE pass -> 1 + 1 = 2.
      *> The two legs differ in the DELTA, not the absolute value, which
      *> is what "the same amount" requires and what distinguishes it
      *> from an assignment of the search index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRVID.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 5 TIMES INDEXED BY IX1.
       01 WS-D USAGE IS INDEX.
       01 WS-A PIC 9 VALUE 0.
       01 WS-B PIC 9 VALUE 0.
       01  WS-A-E PIC X.
       01  WS-B-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-E (1).
           MOVE 2 TO WS-E (2).
           MOVE 3 TO WS-E (3).
           MOVE 4 TO WS-E (4).
           MOVE 5 TO WS-E (5).
           SET IX1 TO 2.
           SET WS-D TO IX1.
           SET IX1 TO 1.
           SEARCH WS-E VARYING WS-D
               AT END DISPLAY "L31A=ATEND"
               WHEN WS-E(IX1) = 4
                   SET WS-A TO IX1
           END-SEARCH.
           SET IX1 TO WS-D.
           SET WS-B TO IX1.
           MOVE WS-A TO WS-A-E
           MOVE WS-B TO WS-B-E
           DISPLAY "L31A IX=" WS-A-E " D=" WS-B-E.
           SET IX1 TO 1.
           SET WS-D TO IX1.
           SET IX1 TO 3.
           SEARCH WS-E VARYING WS-D
               AT END DISPLAY "L31B=ATEND"
               WHEN WS-E(IX1) = 4
                   SET WS-A TO IX1
           END-SEARCH.
           SET IX1 TO WS-D.
           SET WS-B TO IX1.
           MOVE WS-A TO WS-A-E
           MOVE WS-B TO WS-B-E
           DISPLAY "L31B IX=" WS-A-E " D=" WS-B-E.
           EXIT PROGRAM.
       END PROGRAM L1SRVID.
      *>--- test
      *> id: l1_search_varying_integer_item
      *> rules: [GR-14.9.37.4-3]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.37.4 GR3b 2 — "If identifier-2 references an
      *> integer data item, that data item is incremented by the value
      *> one at the same time as the search index is incremented."
      *> The amount is the LITERAL one, not the search index's value or
      *> delta-in-anything-else, so the item's final value is its
      *> starting value plus the number of unsuccessful passes GR4 made.
      *> Leg A: N starts at 10, search index at 1, match at occurrence
      *>        4 = three passes -> 13.
      *> Leg B: N starts at 10, search index at 3, match at occurrence
      *>        4 = one pass -> 11.
      *> Leg A also separates GR3b2 from an assignment: were the item
      *> set from the index it would read 04, and were it incremented by
      *> the index it would read 16.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRVIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 5 TIMES INDEXED BY IX1.
       01 WS-N PIC 9(2) VALUE 0.
       01 WS-A PIC 9 VALUE 0.
       01  WS-A-E PIC X.
       01  WS-N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-E (1).
           MOVE 2 TO WS-E (2).
           MOVE 3 TO WS-E (3).
           MOVE 4 TO WS-E (4).
           MOVE 5 TO WS-E (5).
           MOVE 10 TO WS-N.
           SET IX1 TO 1.
           SEARCH WS-E VARYING WS-N
               AT END DISPLAY "L32A=ATEND"
               WHEN WS-E(IX1) = 4
                   SET WS-A TO IX1
           END-SEARCH.
           MOVE WS-A TO WS-A-E
           MOVE WS-N TO WS-N-E
           DISPLAY "L32A IX=" WS-A-E " N=" WS-N-E.
           MOVE 10 TO WS-N.
           SET IX1 TO 3.
           SEARCH WS-E VARYING WS-N
               AT END DISPLAY "L32B=ATEND"
               WHEN WS-E(IX1) = 4
                   SET WS-A TO IX1
           END-SEARCH.
           MOVE WS-A TO WS-A-E
           MOVE WS-N TO WS-N-E
           DISPLAY "L32B IX=" WS-A-E " N=" WS-N-E.
           EXIT PROGRAM.
       END PROGRAM L1SRVIN.
      *>--- test
      *> id: l1_search_varying_other_table_index
      *> rules: [GR-14.9.37.4-3]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.37.4 GR3c 2 — "If index-name-1 is not one of the
      *> indexes specified in the INDEXED phrase in the OCCURS clause
      *> associated with identifier-1, the search index is the same as
      *> in General rule 3a. The index referenced by index-name-1 is
      *> incremented by one occurrence number at the same time as the
      *> search index is incremented." Plus GR3's closing sentence,
      *> "All other indexes associated with identifier-1 are unchanged".
      *> WS-E is INDEXED BY IX1 IX2 and holds 1..5; WS-F is a different
      *> table INDEXED BY JX. IX1 starts at 1, IX2 at 5, JX at 3, and
      *> the statement is SEARCH WS-E VARYING JX.
      *>   IX1 = 4  — the search index is still GR3a's first index-name
      *>              and GR1a leaves it at the matching occurrence.
      *>   JX  = 6  — three unsuccessful passes, three occurrence
      *>              numbers: 3 + 3. §2023:13.18.38.4 GR2 guarantees an
      *>              index accepts at least (1 - 5) through (2 * 5),
      *>              so 6 is inside the required range of a 5-element
      *>              table's index.
      *>   IX2 = 5  — an index of identifier-1 that was not indicated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRVOT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 5 TIMES INDEXED BY IX1 IX2.
       01 WS-U.
          05 WS-F PIC 9 OCCURS 5 TIMES INDEXED BY JX.
       01 WS-A PIC 9 VALUE 0.
       01 WS-B PIC 9 VALUE 0.
       01 WS-C PIC 9 VALUE 0.
       01  WS-A-E PIC X.
       01  WS-B-E PIC X.
       01  WS-C-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-E (1).
           MOVE 2 TO WS-E (2).
           MOVE 3 TO WS-E (3).
           MOVE 4 TO WS-E (4).
           MOVE 5 TO WS-E (5).
           MOVE 0 TO WS-F (1).
           MOVE 0 TO WS-F (2).
           MOVE 0 TO WS-F (3).
           MOVE 0 TO WS-F (4).
           MOVE 0 TO WS-F (5).
           SET IX1 TO 1.
           SET IX2 TO 5.
           SET JX TO 3.
           SEARCH WS-E VARYING JX
               AT END DISPLAY "L42=ATEND"
               WHEN WS-E(IX1) = 4
                   SET WS-A TO IX1
                   DISPLAY "L42=FOUND"
           END-SEARCH.
           SET WS-B TO JX.
           SET WS-C TO IX2.
           MOVE WS-A TO WS-A-E
           DISPLAY "L42-IX1=" WS-A-E.
           MOVE WS-B TO WS-B-E
           DISPLAY "L42-JX=" WS-B-E.
           MOVE WS-C TO WS-C-E
           DISPLAY "L42-IX2=" WS-C-E.
           EXIT PROGRAM.
       END PROGRAM L1SRVOT.
      *>--- test
      *> id: l1_search_varying_same_table_index
      *> rules: [GR-14.9.37.4-3]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.37.4 GR3c 1 — "If index-name-1 is specified in the
      *> INDEXED BY phrase in the OCCURS clause associated with
      *> identifier-1, the index referenced by index-name-1 IS the
      *> search index." Not an extra varied index: the search index
      *> itself, which displaces the GR3a default.
      *> The table is INDEXED BY IX1 IX2 and holds 1..5. IX1 (the GR3a
      *> default) is pre-set to 5 and IX2 to 2, and the statement is
      *> SEARCH WS-E VARYING IX2. Three consequences follow and all
      *> three are printed:
      *>   the scan STARTS from IX2's value (GR4 reads the search
      *>   index's initial setting: 2, not IX1's 5);
      *>   it ENDS at the matching occurrence (GR1a: IX2 = 4);
      *>   IX1 is UNCHANGED (GR3's closing sentence: 5).
      *> Had IX1 remained the search index the scan would have begun at
      *> occurrence 5 and run off the end, taking AT END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRVSM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC 9 OCCURS 5 TIMES INDEXED BY IX1 IX2.
       01 WS-A PIC 9 VALUE 0.
       01 WS-B PIC 9 VALUE 0.
       01  WS-A-E PIC X.
       01  WS-B-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-E (1).
           MOVE 2 TO WS-E (2).
           MOVE 3 TO WS-E (3).
           MOVE 4 TO WS-E (4).
           MOVE 5 TO WS-E (5).
           SET IX1 TO 5.
           SET IX2 TO 2.
           SEARCH WS-E VARYING IX2
               AT END DISPLAY "L41=ATEND"
               WHEN WS-E(IX2) = 4
                   SET WS-A TO IX2
                   DISPLAY "L41=FOUND"
           END-SEARCH.
           SET WS-B TO IX1.
           MOVE WS-A TO WS-A-E
           DISPLAY "L41-IX2=" WS-A-E.
           MOVE WS-B TO WS-B-E
           DISPLAY "L41-IX1=" WS-B-E.
           EXIT PROGRAM.
       END PROGRAM L1SRVSM.
      *>--- test
      *> id: pb5121_search_index_below_table
      *> rules: [GR-14.9.37.4-4]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5121 - a format 1 SEARCH entered with the index BELOW the table, from COBOL-2002.
      *>
      *> §2023:14.9.37.4 GR4 (checked with scripts/spec/cite.py --check): if the search index at the start "corresponds
      *> to an occurrence number that is negative, zero, or greater than the highest permissible occurrence number for
      *> identifier-1, the search operation is unsuccessful". The PERFORM below leaves IX at occurrence 0, so the AT END
      *> phrase runs and no WHEN condition is evaluated. COBOL-85 starts the scan instead
      *> (pb5121_search_index_below_table_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5121B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-INIT PIC X(5) VALUE "ABCDE".
       01  TBL REDEFINES TBL-INIT.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM NULL-PARA VARYING IX FROM 2 BY -1 UNTIL IX < 1.
           SEARCH ELT AT END DISPLAY "AT END"
               WHEN IX = 2 DISPLAY "FOUND AT 2".
           GOBACK.
       NULL-PARA.
           EXIT.
       END PROGRAM PB5121B.
      *>--- test
      *> id: pb5121_search_index_below_table_85
      *> rules: [GR-14.9.37.4-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5121 - a format 1 SEARCH entered with the index BELOW the table, at COBOL-85.
      *>
      *> §1985:VI.6.22.4 GR2 (checked with scripts/spec/cite.py --check): an index that "is greater than the highest
      *> permissible occurrence number for identifier-1, the search is terminated immediately"; otherwise the search
      *> "operates by evaluating the conditions in the order that they are written" and, when none holds, the index
      *> "is incremented to obtain reference to the next occurrence". §1985:VI.6.23.4 GR2: a PERFORM may leave the
      *> index "outside the range of its associated table". Only the upper bound ends the search at the start, so the
      *> PERFORM below leaves IX at occurrence 0 (not greater than 5), the scan evaluates IX = 2 at occurrence 0
      *> (false), 1 (false) and 2 (true), and the output is FOUND AT 2.
      *> From 2002 the start test also refuses an index below 1 (pb5121_search_index_below_table).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5121A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-INIT PIC X(5) VALUE "ABCDE".
       01  TBL REDEFINES TBL-INIT.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM NULL-PARA VARYING IX FROM 2 BY -1 UNTIL IX < 1.
           SEARCH ELT AT END DISPLAY "AT END"
               WHEN IX = 2 DISPLAY "FOUND AT 2".
           EXIT PROGRAM.
       NULL-PARA.
           EXIT.
       END PROGRAM PB5121A.
      *>--- test
      *> id: pb5302_search_advance_below_table_85
      *> rules: [GR-14.9.37.4-4]
      *> accept: [85]
      *>---
      *> kb/Work PB5302 - a format 1 SEARCH entered with the index TWO below the table, at COBOL-85.
      *>
      *> §1985:VI.6.22.4 GR2a (checked with scripts/spec/cite.py --check): only an index greater than the highest
      *> permissible occurrence number ends the search at its start, so the scan starts at IX = -1 (kb/Work PB5121).
      *> §1985:VI.6.22.4 GR2b: after an unsuccessful pass the index is incremented and the process repeats "unless
      *> the new value of the index-name settings for identifier-1 corresponds to a table element outside the
      *> permissible range of occurrence values, in which case the search terminates as indicated in 2a above".
      *> The new value 0 is outside the range, so the search ends with AT END. (GR10: the Figure 1 flow, which
      *> loops back to the "greater than" test only, "is not intended to dictate implementation".) An index of 0
      *> at the start advances to occurrence 1 instead (pb5121_search_index_below_table_85).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5302A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL-INIT PIC X(5) VALUE "ABCDE".
       01  TBL REDEFINES TBL-INIT.
           05  ELT PIC X OCCURS 5 TIMES INDEXED BY IX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           PERFORM NULL-PARA VARYING IX FROM 3 BY -2 UNTIL IX < 1.
           SEARCH ELT AT END DISPLAY "AT END"
               WHEN IX = 2 DISPLAY "FOUND AT 2".
           EXIT PROGRAM.
       NULL-PARA.
           EXIT.
       END PROGRAM PB5302A.
      *>--- test
      *> id: l1_search_all_gr5_preconditions
      *> rules: [GR-14.9.37.4-5]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.37.4 GR5 SEARCH statement, FORMAT 2 (all) — "At the
      *> start of the execution of a SEARCH statement with the ALL
      *> phrase specified, the following conditions shall be true:
      *> a) The contents of each key data item referenced in the WHEN
      *> phrase shall be sequenced in the table according to the
      *> ASCENDING or DESCENDING phrase associated with that key data
      *> item. ... b) If identifier-1 is subordinate to one or more
      *> data description entries that contain an OCCURS clause, the
      *> evaluation of the conditions within a WHEN phrase that
      *> reference a key data item subordinate to identifier-1 shall
      *> result in the same occurrence number for any subscripts
      *> associated with a given level of the superordinate tables."
      *>   python scripts/spec/cite.py --check 14.9.37.4 "The contents
      *>   of each key data item referenced in the WHEN phrase shall be
      *>   sequenced in the table according to the ASCENDING or
      *>   DESCENDING phrase associated with that key data item."
      *>   -> OK  §2023:14.9.37.4 GR5a  (General rules)
      *>   python scripts/spec/cite.py --check 14.9.37.4 "If
      *>   identifier-1 is subordinate to one or more data description
      *>   entries that contain an OCCURS clause, the evaluation of the
      *>   conditions within a WHEN phrase that reference a key data
      *>   item subordinate to identifier-1 shall result in the same
      *>   occurrence number for any subscripts associated with a given
      *>   level of the superordinate tables."
      *>   -> OK  §2023:14.9.37.4 GR5b  (General rules)
      *>
      *> ⛔ WHAT IS OBSERVABLE ABOUT A RULE ADDRESSED TO THE PROGRAM.
      *> GR5 states conditions the PROGRAM shall meet, and GR6 defines
      *> what happens when they are not met — so the implementation
      *> obligation GR5 carries is the one on its SATISFIED side: when
      *> both conditions hold, the undefinedness of GR6 does not apply
      *> and the search shall find the element. Annex A.2 item 49 says
      *> exactly this from the other direction, listing the SEARCH ALL
      *> outcome as undefined "unless" GR5's b) and c) hold. With a
      *> unique match GR7 does not apply either, so the outcome is
      *> fully determined: GR9 — "If all the conditions are satisfied,
      *> the search operation is successful and execution proceeds as
      *> indicated in General rule 1a." — and GR1a — "the index being
      *> varied by the search operation remains set at the occurrence
      *> number that caused a WHEN condition to be satisfied".
      *>
      *> BOTH LEGS OF GR5a ARE WRITTEN. WS-E declares ASCENDING KEY IS
      *> WS-K1 WS-K2 and holds keys in that order; WS-DE declares
      *> DESCENDING KEY IS WS-DK and holds 9, 7, 5, 3, 1. Each table's
      *> contents are sequenced according to ITS OWN phrase, which is
      *> what GR5a demands, and the two directions are searched
      *> separately.
      *>   ⛔ GR5a IS PER KEY, NOT MERELY COMPOSITE — do not "simplify"
      *> the literals below. GR5a reads "the contents of EACH key data
      *> item ... shall be sequenced ... according to the ASCENDING or
      *> DESCENDING phrase associated with THAT key data item", and
      *> §2023:13.18.38.4 GR3 says it the same way for the OCCURS side: "the
      *> contents of the data items referenced by data-name-2 shall be
      *> in ascending order if the ASCENDING phrase is specified".
      *>   python scripts/spec/cite.py --check 13.18.38.4 "the contents
      *>   of the data items referenced by data-name-2 shall be in
      *>   ascending order if the ASCENDING phrase is specified"
      *>   -> OK  §2023:13.18.38.4 GR3  (General rules)
      *> WS-K2 is referenced in a WHEN condition, so its OWN column has
      *> to ascend, not just the composite (K1,K2). The data below is
      *> laid out so BOTH readings hold at once — outer 1 carries
      *> (1,1)(2,7)(3,8)(4,9) and outer 2 carries (1,3)(2,5)(2,7)(3,9),
      *> each of K1 and K2 ascending down its own column. If K2 were
      *> allowed to fall (e.g. a trailing (3,1)) the fixture would sit
      *> on GR6's undefined branch — the branch A.2 item 49 resolves to
      *> GR-14.9.37.4-6 — and the expected index below would not be
      *> derivable at all.
      *>
      *> ⛔ GR5b IS THE BRANCH NO EXISTING GOLDEN REACHES. WS-E is
      *> subordinate to WS-O, which has an OCCURS clause, so
      *> §2023:14.9.37.3 SR3 ("Identifier-1 may be contained within one or
      *> more other tables, for which the subscripting is still
      *> required") makes SEARCH ALL WS-E (OX) the correct spelling and
      *> §2023:14.9.37.4 GR1 puts the superordinate occurrence in the
      *> programmer's hands: "The subscript that is used to determine
      *> the occurrence of each superordinate table to search is
      *> specified by the user in the WHEN phrases." Both WHEN
      *> conditions here name OX — the same occurrence number at the
      *> outer level — so GR5b is satisfied NON-VACUOUSLY: two
      *> conditions, two subscripts, equal.
      *>   The data makes the leg distinguishable. OX is set to 2, and
      *> the pair (2,7) sits at INNER occurrence 3 of outer occurrence
      *> 2 but at inner occurrence 2 of outer occurrence 1. An
      *> implementation that ignored the superordinate subscript and
      *> searched occurrence 1 would print G5B-HIT=2 and G5B-D=B.
      *>   OX itself must come back unchanged: GR1 modifies "only the
      *> setting of an index associated with identifier-1", and GR8
      *> adds "Any other indexes associated with identifier-1 remain
      *> unchanged by the search operation."
      *>
      *> EXPECTED, DERIVED:
      *>   G5B-HIT=3   the unique element of WS-E (2, *) whose K1 is 2
      *>               and whose K2 is 7 is occurrence 3 (GR1a).
      *>   G5B-D=R     that element's data character, confirming the
      *>               index identifies the intended row and not a
      *>               same-keyed row of another outer occurrence.
      *>   G5B-OX=2    the superordinate index is untouched (GR8).
      *>   G5A-HIT=4   in the DESCENDING table 9,7,5,3,1 the element
      *>               whose key is 3 is occurrence 4.
      *>   G5A-V=Y     that element's data character.
      *> SET IX/DX TO 1 before each search is harmless under GR9 ("The
      *> initial setting of the search index is ignored"); it is
      *> written so the fixture cannot depend on an unset index.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRAG5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OUT.
          05 WS-O OCCURS 2 TIMES INDEXED BY OX.
             10 WS-E OCCURS 4 TIMES
                     ASCENDING KEY IS WS-K1 WS-K2
                     INDEXED BY IX.
                15 WS-K1 PIC 9.
                15 WS-K2 PIC 9.
                15 WS-D  PIC X.
       01 WS-DT.
          05 WS-DE OCCURS 5 TIMES
                   DESCENDING KEY IS WS-DK
                   INDEXED BY DX.
             10 WS-DK PIC 9.
             10 WS-DV PIC X.
       01 R1 PIC 9.
       01 R2 PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "11A" TO WS-E (1, 1).
           MOVE "27B" TO WS-E (1, 2).
           MOVE "38C" TO WS-E (1, 3).
           MOVE "49D" TO WS-E (1, 4).
           MOVE "13P" TO WS-E (2, 1).
           MOVE "25Q" TO WS-E (2, 2).
           MOVE "27R" TO WS-E (2, 3).
           MOVE "39S" TO WS-E (2, 4).
           MOVE "9V" TO WS-DE (1).
           MOVE "7W" TO WS-DE (2).
           MOVE "5X" TO WS-DE (3).
           MOVE "3Y" TO WS-DE (4).
           MOVE "1Z" TO WS-DE (5).
           SET OX TO 2.
           SET IX TO 1.
           SEARCH ALL WS-E (OX)
               AT END DISPLAY "G5B=ATEND"
               WHEN WS-K1 (OX, IX) = 2
                AND WS-K2 (OX, IX) = 7
                   SET R1 TO IX
                   DISPLAY "G5B-HIT=" R1
                   DISPLAY "G5B-D=" WS-D (OX, IX)
           END-SEARCH.
           SET R2 TO OX.
           DISPLAY "G5B-OX=" R2.
           SET DX TO 1.
           SEARCH ALL WS-DE
               AT END DISPLAY "G5A=ATEND"
               WHEN WS-DK (DX) = 3
                   SET R1 TO DX
                   DISPLAY "G5A-HIT=" R1
                   DISPLAY "G5A-V=" WS-DV (DX)
           END-SEARCH.
           GOBACK.
       END PROGRAM L1SRAG5.
      *>--- test
      *> id: l1_search_all_unsequenced_no_match
      *> rules: [GR-14.9.37.4-6]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.37.4 GR6b — "If no such setting of the search index
      *> exists, the final setting of the search index is undefined, the
      *> EC-RANGE-SEARCH-NO-MATCH exception condition is set to exist,
      *> and execution proceeds as in General rule 1b."
      *> GR6 applies only "If any condition specified in General rule 5
      *> is not satisfied", so this program VIOLATES GR5 a) on purpose:
      *> the OCCURS clause declares ASCENDING KEY IS WS-K and the
      *> program stores 09, 07, 05, 03, 01 — descending. That is the
      *> premise a SEARCH ALL over correctly-ordered keys cannot reach,
      *> and it is what separates GR6 from GR9.
      *> GR6 a) is deliberately NOT the branch under test: it offers the
      *> implementation two observably different outcomes and says "It
      *> is undefined which of these alternatives occurs", so no
      *> deterministic expectation exists for it. GR6 b) has exactly one
      *> outcome, and it is reached here because no occurrence holds 04.
      *> Expected: AT END is taken (GR1b1) and the last exception status
      *> names the condition GR6b sets. The final setting of the search
      *> index is undefined and is therefore never displayed.
       >>TURN EC-RANGE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRA6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-KE OCCURS 5 TIMES
             ASCENDING KEY IS WS-K INDEXED BY KX.
             10 WS-K PIC 9(2).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 9 TO WS-K (1).
           MOVE 7 TO WS-K (2).
           MOVE 5 TO WS-K (3).
           MOVE 3 TO WS-K (4).
           MOVE 1 TO WS-K (5).
           SEARCH ALL WS-KE
               AT END DISPLAY "G6=ATEND"
               WHEN WS-K(KX) = 4
                   DISPLAY "G6=FOUND"
           END-SEARCH.
           IF FUNCTION EXCEPTION-STATUS = "EC-RANGE-SEARCH-NO-MATCH"
               DISPLAY "G6-EC=NO-MATCH"
           ELSE
               DISPLAY "G6-EC=OTHER"
           END-IF.
           DISPLAY "G6-AFTER".
           GOBACK.
       END PROGRAM L1SRA6.
