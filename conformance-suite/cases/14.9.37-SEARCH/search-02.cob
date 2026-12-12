      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1_search_all_index_and_others
      *> rules: [GR-14.9.37.4-8]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.37.4 GR8 — "The search index is the index referenced
      *> by the first (or only) index-name specified in the INDEXED
      *> phrase in the OCCURS clause associated with identifier-1. Any
      *> other indexes associated with identifier-1 remain unchanged by
      *> the search operation."
      *> WS-KE is INDEXED BY KX KY with ASCENDING KEY IS WS-K holding
      *> 01, 03, 05, 07, 09 — GR5 a) satisfied, GR5 b) vacuous. KX is
      *> pre-set to 5 and KY to 2, and the WHEN names 07, which exactly
      *> one occurrence holds.
      *>   G8-KX=4  KX is the search index. Exactly one setting
      *>            satisfies the WHEN, so GR7 does not apply and GR9's
      *>            success clause routes to GR1a, which leaves the
      *>            search index at the satisfying occurrence — 4. The
      *>            pre-set 5 is not the answer, which also shows GR9's
      *>            "The initial setting of the search index is
      *>            ignored" being honoured.
      *>   G8-KY=2  KY is another index of identifier-1 and Format 2
      *>            has no VARYING phrase that could reach it, so it
      *>            still holds the 2 it was set to.
      *> §2023:14.9.37.3 SR8 is respected: data-name-1 is subscripted by the
      *> FIRST index-name associated with identifier-1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1SRA8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-KE OCCURS 5 TIMES
             ASCENDING KEY IS WS-K INDEXED BY KX KY.
             10 WS-K PIC 9(2).
       01 WS-A PIC 9 VALUE 0.
       01 WS-B PIC 9 VALUE 0.
       01  WS-A-E PIC X.
       01  WS-B-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO WS-K (1).
           MOVE 3 TO WS-K (2).
           MOVE 5 TO WS-K (3).
           MOVE 7 TO WS-K (4).
           MOVE 9 TO WS-K (5).
           SET KX TO 5.
           SET KY TO 2.
           SEARCH ALL WS-KE
               AT END DISPLAY "G8=ATEND"
               WHEN WS-K(KX) = 7
                   SET WS-A TO KX
                   DISPLAY "G8=FOUND"
           END-SEARCH.
           SET WS-B TO KY.
           MOVE WS-A TO WS-A-E
           DISPLAY "G8-KX=" WS-A-E.
           MOVE WS-B TO WS-B-E
           DISPLAY "G8-KY=" WS-B-E.
           EXIT PROGRAM.
       END PROGRAM L1SRA8.
      *>--- test
      *> id: pb447_search_all_index_stays_in_table
      *> rules: [GR-14.9.37.4-9, DOC-A.1-170]
      *> accept: [85, 2002]
      *>---
      *> ISO §2023:14.9.37.4 — WHERE EACH SEARCH FORMAT LEAVES ITS SEARCH
      *> INDEX. The standard writes the scan twice and the two texts
      *> disagree, so this program asserts BOTH, in one run, at the
      *> edition both formats already existed in (kb/Work PB447).
      *>
      *> A — Format 2, unsuccessful. GR9: "At no time is it set to a
      *>     value that exceeds the value that corresponds to the last
      *>     element of the table or is less than the value that
      *>     corresponds to the first element of the table." The same
      *>     rule ends "the final setting of the search index is
      *>     undefined", so the program asserts the RANGE and not a
      *>     particular occurrence — being inside the table is the
      *>     promise; which occurrence is not.
      *> B — Format 1, unsuccessful. GR4: "the search index is
      *>     incremented by one occurrence number. The process is then
      *>     repeated using the new index setting unless the new value
      *>     for the search index corresponds to a table element
      *>     outside the permissible range of occurrence values." The
      *>     new value is formed and then judged, so the index ends at
      *>     6 over five occurrences — determined, and pinned exactly.
      *> C — Format 2 over an occurs-depending table. §2023:13.18.38.4 GR7
      *>     makes the CURRENT count the last element, so GR9's bound
      *>     is 3 here although storage for 5 exists.
      *> D — Format 2, successful. GR1 a): the index "remains set at
      *>     the occurrence number that caused a WHEN condition to be
      *>     satisfied"; one occurrence holds 5, so GR7's "undefined
      *>     which one" does not arise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB447IX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N  PIC 99.
       01 C  PIC 9 VALUE 3.
       01 T.
          05 EL OCCURS 5 TIMES
             ASCENDING KEY IS K INDEXED BY KX.
             10 K PIC 9.
       01 U.
          05 EY OCCURS 1 TO 5 TIMES DEPENDING ON C
             ASCENDING KEY IS J INDEXED BY JX.
             10 J PIC 9.
       01  N-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 1 TO K (1).
           MOVE 3 TO K (2).
           MOVE 5 TO K (3).
           MOVE 7 TO K (4).
           MOVE 9 TO K (5).
           MOVE 1 TO J (1).
           MOVE 3 TO J (2).
           MOVE 5 TO J (3).
           SEARCH ALL EL
               AT END SET N TO KX
                   IF N >= 1 AND N <= 5
                       DISPLAY "A=IN-RANGE"
                   ELSE
                       MOVE N TO N-E
                       DISPLAY "A=OUT-OF-RANGE " N-E
                   END-IF
               WHEN K (KX) = 4
                   DISPLAY "A=FOUND"
           END-SEARCH.
           SET KX TO 1.
           SEARCH EL
               AT END SET N TO KX
                   MOVE N TO N-E
                   DISPLAY "B=" N-E
               WHEN K (KX) = 4
                   DISPLAY "B=FOUND"
           END-SEARCH.
           SEARCH ALL EY
               AT END SET N TO JX
                   IF N >= 1 AND N <= C
                       DISPLAY "C=IN-RANGE"
                   ELSE
                       MOVE N TO N-E
                       DISPLAY "C=OUT-OF-RANGE " N-E
                   END-IF
               WHEN J (JX) = 4
                   DISPLAY "C=FOUND"
           END-SEARCH.
           SEARCH ALL EL
               AT END DISPLAY "D=ATEND"
               WHEN K (KX) = 5
                   SET N TO KX
                   MOVE N TO N-E
                   DISPLAY "D=" N-E
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM PB447IX.
      *>--- test
      *> id: pb443_search_identifier_1
      *> rules: [SR-14.9.37.3-1, SR-14.9.37.3-2, SR-14.9.37.3-3, SR-14.9.37.3-9, SR-14.9.37.3-11]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4609: accept is 2023, not 2014 (PB4577 had it at 2014). `SEARCH INNER (OX)` writes an enclosing table's subscript on SEARCH
      *> identifier-1, which the 2002 text, the 2009 committee draft and the 2014 FCD 1.0 (14.9.34.2 ALL FORMATS rule 1) refuse ("Identifier-1 shall
      *> not be subscripted or reference modified") and only COBOL-2023 permits (14.9.37.3 SR2, SR3): construct
      *> search-identifier-1-enclosing-subscript-2023. The legal spelling of the same search at every edition is the bare one
      *> (conformance:cases/14.9.37-SEARCH/pb4577_search_bare_nested_table_85).
      *> kb/Work PB443 - the LEGAL half of SEARCH's identifier-1 rules (ISO 14.9.37.3 SR1-SR3, ALL FORMATS),
      *> every case one the rule that refuses its siblings ADMITS. The expected output is derived from the
      *> rules, never from a run:
      *>   SEARCH E IN G2       - 8.4.2.2 says qualification is what establishes uniqueness, and 14.9.37.4
      *>                          GR1 says the statement varies "the first or only index associated with
      *>                          identifier-1", so identifier-1 is G2's E and the index varied is IX2.
      *>                          G1 is declared FIRST and holds NO matching key, so a base-word lookup that
      *>                          broke the tie by declaration order would scan G1 and reach AT END.
      *>   SEARCH E OF G2       - OF and IN are the same qualifier connective (8.4.2.2.2 Format 1), so this
      *>                          spelling must give the identical answer.
      *>   SEARCH ALL E IN G2   - SR1-SR3 are ALL FORMATS; Format 2 prints the same identifier-1 operand.
      *>                          14.9.37.4 GR9 leaves the technique to the implementor, so only the FOUND
      *>                          occurrence is asserted, which GR1a fixes: the index is left at the
      *>                          occurrence whose WHEN was satisfied.
      *>   SEARCH INNER (OX)    - SR2 forbids a subscript at the SEARCHED level, and ONLY there, so a
      *>                          superordinate one is admitted: a screen banning subscripts outright would
      *>                          reject this. OX is 2, and GR1's "the subscript that is used to determine the
      *>                          occurrence of each superordinate table to search is specified by the user in
      *>                          the WHEN phrases" makes the searched row the SECOND, K values 21..24.
      *>   SEARCH INNER (bare)  - THE SAME NESTED TABLE WITH NO SUBSCRIPT AT ALL, and it is equally legal.
      *>                          SR3 ("identifier-1 may be contained within one or more other tables, for
      *>                          which the subscripting is still required") reads like a demand on
      *>                          identifier-1, and GR1 says where that subscripting actually is: in the WHEN
      *>                          phrases. So the two spellings must give the SAME answer - written here with
      *>                          OX still 2, so the row searched is again the second. The CCVS suite writes
      *>                          only this form (NC233A: SEARCH ALL GRP2-ENTRY ... WHEN SEC (IDX-1, IDX-2)).
      *>   SEARCH ALL ... CN OF K2 - 8.4.2.2 Format 2 decides which level-88 a qualified condition-name
      *>                          names. The KEY phrase is "ASCENDING KEY IS K2 K1", so K2 is the MOST
      *>                          significant key (13.18.38.4 GR3) and referencing it alone satisfies SR11
      *>                          ("all preceding data-names ... shall also be referenced" - there are
      *>                          none). CN OF K2 has VALUE 07, and the table is sequenced on K2, so the
      *>                          match is the occurrence whose K2 is 07.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB443ID1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> The DECOY is declared first: a first-match lookup on the base word 'E' resolves here.
       01  G1.
           05  E OCCURS 4 TIMES ASCENDING KEY IS K INDEXED BY IX1.
               10  K PIC 99.
       01  G2.
           05  E OCCURS 4 TIMES ASCENDING KEY IS K INDEXED BY IX2.
               10  K PIC 99.
       01  NEST.
           05  OUTER OCCURS 2 TIMES INDEXED BY OX.
               10  INNER OCCURS 4 TIMES INDEXED BY IX3.
                   15  NK PIC 99.
       01  CTAB.
           05  CE OCCURS 4 TIMES
               ASCENDING KEY IS K2 K1 INDEXED BY IX4.
               10  K1 PIC 99.
                   88  CN VALUE 03.
               10  K2 PIC 99.
                   88  CN VALUE 07.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 91 TO K IN G1 (1).
           MOVE 92 TO K IN G1 (2).
           MOVE 93 TO K IN G1 (3).
           MOVE 94 TO K IN G1 (4).
           MOVE 11 TO K IN G2 (1).
           MOVE 12 TO K IN G2 (2).
           MOVE 13 TO K IN G2 (3).
           MOVE 14 TO K IN G2 (4).
           MOVE 11 TO NK (1 1).
           MOVE 12 TO NK (1 2).
           MOVE 13 TO NK (1 3).
           MOVE 14 TO NK (1 4).
           MOVE 21 TO NK (2 1).
           MOVE 22 TO NK (2 2).
           MOVE 23 TO NK (2 3).
           MOVE 24 TO NK (2 4).
           MOVE 09 TO K1 (1). MOVE 05 TO K2 (1).
           MOVE 08 TO K1 (2). MOVE 06 TO K2 (2).
           MOVE 07 TO K1 (3). MOVE 07 TO K2 (3).
           MOVE 06 TO K1 (4). MOVE 08 TO K2 (4).
           SET IX1 TO 1.
           SET IX2 TO 1.
           SEARCH E IN G2
               AT END DISPLAY "SERIAL-IN NONE"
               WHEN K IN G2 (IX2) = 13
                   DISPLAY "SERIAL-IN " K IN G2 (IX2)
           END-SEARCH.
           SET IX1 TO 1.
           SET IX2 TO 1.
           SEARCH E OF G2
               AT END DISPLAY "SERIAL-OF NONE"
               WHEN K OF G2 (IX2) = 13
                   DISPLAY "SERIAL-OF " K OF G2 (IX2)
           END-SEARCH.
           SEARCH ALL E IN G2
               AT END DISPLAY "ALL-IN NONE"
               WHEN K IN G2 (IX2) = 12
                   DISPLAY "ALL-IN " K IN G2 (IX2)
           END-SEARCH.
           SET OX TO 2.
           SET IX3 TO 1.
           SEARCH INNER (OX)
               AT END DISPLAY "NESTED NONE"
               WHEN NK (OX IX3) = 23
                   DISPLAY "NESTED " NK (OX IX3)
           END-SEARCH.
           SET IX3 TO 1.
           SEARCH INNER
               AT END DISPLAY "NESTBARE NONE"
               WHEN NK (OX IX3) = 23
                   DISPLAY "NESTBARE " NK (OX IX3)
           END-SEARCH.
           SEARCH ALL CE
               AT END DISPLAY "COND NONE"
               WHEN CN OF K2 (IX4)
                   DISPLAY "COND " K1 (IX4) " " K2 (IX4)
           END-SEARCH.
           GOBACK.
       END PROGRAM PB443ID1.
      *>--- test
      *> id: pb4577-search-all-enclosing-subscript-below-2023
      *> rules: [SR-14.9.37.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4609 (PB4577) - the SEARCH ALL twin of pb4577-search-enclosing-subscript-below-2023: both formats print the same
      *> identifier-1 operand (14.9.37.3 SR1-SR3 are ALL-FORMATS rules) and resolve it in the one place, so SEARCH ALL H (GI)
      *> is a COBOL-2023 permission as SEARCH H (GI) is. Refused at COBOL-85, COBOL-2002 and COBOL-2014 with COBOL0900.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4577N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(6) VALUE "123789".
       01  T REDEFINES T-VALS.
           05  G OCCURS 2 TIMES INDEXED BY GI.
               10  H PIC 9 OCCURS 3 TIMES ASCENDING KEY IS H
                   INDEXED BY HI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET GI TO 2.
           SEARCH ALL H (GI)
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) = 9
                   DISPLAY "FOUND " H (GI, HI)
           END-SEARCH.
           STOP RUN.
      *>--- test
      *> id: pb4577-search-enclosing-subscript-below-2023
      *> rules: [SR-14.9.37.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB4609 (PB4577) - SEARCH H (GI), where GI subscripts the table G that encloses H, is a COBOL-2023 permission
      *> (ISO/IEC 1989:2023 14.9.37.3 SR2, SR3). The 2002 text, the 2009 committee draft and the 2014 FCD 1.0 (14.9.34.2 ALL FORMATS rule 1) say
      *> "Identifier-1 shall not be subscripted or reference modified", so at COBOL-85, COBOL-2002 and COBOL-2014 the program is
      *> refused with COBOL0900 (search-identifier-1-enclosing-subscript-2023).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4577N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(6) VALUE "123789".
       01  T REDEFINES T-VALS.
           05  G OCCURS 2 TIMES INDEXED BY GI.
               10  H PIC 9 OCCURS 3 TIMES INDEXED BY HI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET GI TO 2.
           SET HI TO 1.
           SEARCH H (GI)
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) > 7
                   DISPLAY "FOUND " H (GI, HI)
           END-SEARCH.
           STOP RUN.
      *>--- test
      *> id: pb4577_search_bare_nested_table_85
      *> rules: [SR-14.9.37.3-2, SR-14.9.37.3-3]
      *> accept: [85]
      *>---
      *> kb/Work PB4577 - the spelling of a nested table's SEARCH that is legal at EVERY edition: identifier-1 BARE. The
      *> 2002 text, the 2009 committee draft and the 2014 FCD 1.0 say "Identifier-1 shall not be subscripted or reference modified", which
      *> this satisfies; COBOL-2023 also admits the enclosing tables' subscripts (pb4577_search_enclosing_subscript_2023).
      *> ISO/IEC 1989:2023 14.9.37.4 GR1 (cite.py --check 14.9.37.4 "The subscript that is used to determine the occurrence
      *> of each superordinate table to search is specified by the user in the WHEN phrases" -> OK) puts the enclosing
      *> occurrence in the WHEN phrases, so GI (2) selects the second row 7 8 9 through H (GI, HI), exactly as the subscripted
      *> spelling would, and the answers are the same as that golden's:
      *>   SEARCH H WHEN H (GI, HI) > 7           - FOUND 8.
      *>   SEARCH ALL H WHEN H (GI, HI) = 9       - FOUND 9.
      *> This is the form the CCVS-85 suite writes (NC233A: SEARCH ALL GRP2-ENTRY ... WHEN SEC (IDX-1, IDX-2)).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4577B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(6) VALUE "123789".
       01  T REDEFINES T-VALS.
           05  G OCCURS 2 TIMES INDEXED BY GI.
               10  H PIC 9 OCCURS 3 TIMES ASCENDING KEY IS H
                   INDEXED BY HI.
       01  H-E1 PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET GI TO 2.
           SET HI TO 1.
           SEARCH H
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) > 7
                   MOVE H (GI, HI) TO H-E1
                   DISPLAY "FOUND " H-E1
           END-SEARCH.
           SEARCH ALL H
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) = 9
                   MOVE H (GI, HI) TO H-E1
                   DISPLAY "FOUND " H-E1
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM PB4577B.
      *>--- test
      *> id: pb4577_search_enclosing_subscript_2023
      *> rules: [SR-14.9.37.3-2, SR-14.9.37.3-3]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB4609 (PB4577) - SEARCH identifier-1 written WITH the subscript of the table that encloses it, a COBOL-2023
      *> permission (construct search-identifier-1-enclosing-subscript-2023). ISO/IEC 1989:2023 14.9.37.3 SR2 (cite.py
      *> --check 14.9.37.3 "identifier-1 shall not be subscripted at the level for which the SEARCH is applicable" -> OK 2))
      *> bans the SEARCHED level's subscript alone, and SR3 (cite.py --check 14.9.37.3 "Identifier-1 may be contained within
      *> one or more other tables, for which the subscripting is still required" -> OK 3)) keeps the enclosing tables'. The 2002
      *> text, the 2009 committee draft (CD 1.2) and the 2014 FCD 1.0 (14.9.34.2 ALL FORMATS rule 1) say "Identifier-1 shall not be subscripted or
      *> reference modified", so the form is refused below 2023 (conformance wiseowl/diagnostics pb4577-*-below-2023).
      *> The table is G (2) of H (3), the digits 1 2 3 and 7 8 9 in storage order. GI is 2, so H (GI) is the second row,
      *> 7 8 9, and the search varies HI from its starting value 1 (14.9.37.4 GR1):
      *>   SEARCH H (GI) WHEN H (GI, HI) > 7        - HI 1 holds 7 (no), HI 2 holds 8: FOUND 8.
      *>   SEARCH H (GI) WHEN H (GI, HI) > 9        - no occurrence qualifies: AT END, NOT FOUND.
      *>   SEARCH ALL H (GI) WHEN H (GI, HI) = 9    - the row is ascending (ASCENDING KEY IS H); the key 9 is found: FOUND 9.
      *> Leg that can fail: the enclosing subscript dropped (the search then runs over the first row, 1 2 3, and prints
      *> NOT FOUND for the first search), or SEARCH ALL refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4577A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-VALS PIC X(6) VALUE "123789".
       01  T REDEFINES T-VALS.
           05  G OCCURS 2 TIMES INDEXED BY GI.
               10  H PIC 9 OCCURS 3 TIMES ASCENDING KEY IS H
                   INDEXED BY HI.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET GI TO 2.
           SET HI TO 1.
           SEARCH H (GI)
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) > 7
                   DISPLAY "FOUND " H (GI, HI)
           END-SEARCH.
           SET HI TO 1.
           SEARCH H (GI)
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) > 9
                   DISPLAY "FOUND " H (GI, HI)
           END-SEARCH.
           SEARCH ALL H (GI)
               AT END DISPLAY "NOT FOUND"
               WHEN H (GI, HI) = 9
                   DISPLAY "FOUND " H (GI, HI)
           END-SEARCH.
           GOBACK.
       END PROGRAM PB4577A.
      *>--- test
      *> id: pb444_search_next_sentence
      *> rules: [SR-14.9.37.3-4, FMT-14.9.37.2, 1985-FMT-VI.6.22.2, 1985-SR-VI.6.22.3-5]
      *> accept: [85]
      *>---
      *> kb/Work PB444 / PB446 - the NEXT SENTENCE alternative of a SEARCH WHEN phrase, in BOTH formats, written
      *> the only way ISO/IEC 1989:2023 permits it: as the WHOLE of the WHEN phrase's body (the printed brace
      *> `{ imperative-statement-2 | NEXT SENTENCE }`, 14.9.37.2) and with NO END-SEARCH phrase - 14.9.37.3 SR4:
      *> "If the END-SEARCH phrase is specified, the NEXT SENTENCE phrase shall not be specified." At --std 85,
      *> the earliest supported edition: both formats print the phrase in all four editions (ARCHAIC in 2023,
      *> COBOL0903), so there is no edition below its introduction to reject it.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *> 14.9.37.4 GR1 a) - "the search operation is terminated immediately; the index being varied by the search
      *>   operation remains set at the occurrence number that caused a WHEN condition to be satisfied; if the WHEN
      *>   phrase contains the NEXT SENTENCE phrase, control is transferred to an implicit CONTINUE statement
      *>   immediately preceding the next separator period".
      *> K(n) = n for n = 1..5 (the VALUE of the redefined area), ascending, so:
      *>   B - Format 1 from occurrence 1: WHEN K = 09 never holds, WHEN K = 02 holds at occurrence 2 and its body is
      *>       NEXT SENTENCE, so B-NINE never prints and the index stays at 2: "B-AFTER  2".
      *>   C - Format 1, no WHEN ever holds: the AT END phrase runs ("C-NONE"), then the sentence ends normally.
      *>   D - Format 2: the one WHEN (K = 04) holds at occurrence 4, NEXT SENTENCE, index stays at 4: "D-AFTER  4".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB444SRCHNS85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-INIT PIC X(10) VALUE "0102030405".
       01  T REDEFINES T-INIT.
           05 E OCCURS 5 ASCENDING KEY K INDEXED BY IX.
              10 K PIC 9(2).
       01  K-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-P.
           SET IX TO 1
           SEARCH E AT END DISPLAY "B-NONE"
              WHEN K (IX) = 09 DISPLAY "B-NINE"
              WHEN K (IX) = 02 NEXT SENTENCE.
           MOVE K (IX) TO K-E1
           DISPLAY "B-AFTER " K-E1.
           SET IX TO 1
           SEARCH E AT END DISPLAY "C-NONE"
              WHEN K (IX) = 09 NEXT SENTENCE.
           DISPLAY "C-DONE".
           SEARCH ALL E AT END DISPLAY "D-NONE"
              WHEN K (IX) = 04 NEXT SENTENCE.
           MOVE K (IX) TO K-E1
           DISPLAY "D-AFTER " K-E1.
           EXIT PROGRAM.
       END PROGRAM PB444SRCHNS85.
      *>--- test
      *> id: pb5193-search-all-key-second-index-cites-1985
      *> rules: [SR-14.9.37.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB5193 - the SEARCH ALL subscript refusal cites the rule of the edition compiled: §1985:VI.6.22.3 SR4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5193KEYSECOND85.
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
               WHEN K (JX) = 05
                   DISPLAY "HIT"
           END-SEARCH.
           STOP RUN.
