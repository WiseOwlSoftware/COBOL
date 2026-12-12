      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb3510-depending-on-each-others-record
      *> rules: [SR-13.18.38.3-17]
      *> portable: unverified
      *>---
      *> kb/Work PB3510 - two records whose tables each depend on the OTHER
      *> record. Neither counter lies in its own table's range (SR20 holds:
      *> they are separate records), but neither is an integer: 13.18.38.3
      *> SR17, "Data-name-1 shall describe an integer" (COBOL0852, once
      *> per table). The binder overflowed its stack here too: resolving the
      *> group operand WS-A resolved its counter WS-B, a group whose own
      *> counter is WS-A, and so on without end. Only an integer counter -
      *> an elementary item - is recorded as a table's DEPENDING item.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3510N3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A.
           05 WS-TA OCCURS 1 TO 5 TIMES DEPENDING ON WS-B PIC X.
       01 WS-B.
           05 WS-TB OCCURS 1 TO 5 TIMES DEPENDING ON WS-A PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO WS-TA (1)
           DISPLAY WS-A
           DISPLAY WS-B
           STOP RUN.
      *>--- test
      *> id: pb3510-depending-on-containing-record
      *> rules: [SR-13.18.38.3-17, SR-13.18.38.3-20]
      *> portable: unverified
      *>---
      *> kb/Work PB3510 (fuzz program fz01530, reduced) - DEPENDING ON names
      *> WS-G, the record that CONTAINS the table WS-T. Two syntax rules of
      *> 13.18.38.3 refuse it: SR17, "Data-name-1 shall describe an integer"
      *> (WS-G is a group item; COBOL0852), and SR20, "The data item
      *> defined by data-name-1 shall not occupy a byte position within the
      *> range of the first byte position defined by the data description
      *> entry containing the OCCURS clause and the last byte position
      *> defined by the record description entry containing that OCCURS
      *> clause" (WS-G occupies every byte of that range; COBOL0857, the
      *> code this refusal expects). The binder overflowed its stack here
      *> before either diagnostic reached the user: resolving the group
      *> operand WS-G resolved its counter, WS-G, again without end.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3510N1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
           05 WS-H.
               10 WS-T OCCURS 1 TO 5 TIMES DEPENDING ON WS-G PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO WS-T (1)
           DISPLAY WS-G
           STOP RUN.
      *>--- test
      *> id: pb3510_depending_counters_admitted
      *> rules: [SR-13.18.38.3-17, SR-13.18.38.3-20, GR-13.18.38.4-8]
      *> accept: [85]
      *>---
      *> kb/Work PB3510 - the OCCURS DEPENDING ON objects ISO 13.18.38.3
      *> ADMITS, beside the four negatives pb3510-depending-on-*. Each
      *> counter is an integer (SR17, "Data-name-1 shall describe an
      *> integer") lying before its table (SR20): N is a sibling of the group
      *> H that holds T, inside the record G; C is a record of its own. The
      *> compiler records only such a counter as the table's DEPENDING item,
      *> and every group operand below is sliced by it (13.18.38.4 GR8).
      *> Expected values: MOVE "ABCDE" TO H - N lies outside H, so GR8 a)
      *> uses N = 3 occurrences: T holds ABC. DISPLAY G - N lies inside G and
      *> G is a sending operand, so GR8 b) uses N = 3: [3ABC]. MOVE "XYZ" TO
      *> G2 - C = 2 (GR8 a)): [XY]. MOVE "4WXYZ" TO G - G is a receiving
      *> operand holding N, so GR8 b) uses its maximum length (6): N = 4 and
      *> T holds WXYZ and a space; DISPLAY G then sends N = 4: [4WXYZ].
      *> Fails if an admitted counter is refused, or a group is not sliced.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3510OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
           05 N PIC 9 VALUE 3.
           05 H.
               10 T PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01 C PIC 9 VALUE 2.
       01 G2.
           05 T2 PIC X OCCURS 1 TO 5 TIMES DEPENDING ON C.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCDE" TO H
           DISPLAY "[" G "]"
           MOVE "XYZ" TO G2
           DISPLAY "[" G2 "]"
           MOVE "4WXYZ" TO G
           DISPLAY "[" G "]"
           EXIT PROGRAM.
       END PROGRAM PB3510OK.
      *>--- test
      *> id: pb3510-depending-on-group-with-picture
      *> rules: [SR-13.18.38.3-17, SR-13.18.38.3-20, SR-13.18.40.3-1]
      *> portable: unverified
      *>---
      *> kb/Work PB3510 - the shape of fuzz program fz01530: WS-VARYING-LEN
      *> is written with a PICTURE, but a subordinate entry makes it a group,
      *> and the table under it depends on it. 13.18.40.3 SR1, "The PICTURE
      *> clause may be specified only at the elementary level"
      *> (COBOL2191); 13.18.38.3 SR17, "Data-name-1 shall describe an
      *> integer" (a group item is not one; COBOL0852, the code this
      *> refusal expects); and SR20 - the group occupies every byte position
      *> from the table's first to its record's last (COBOL0857). The
      *> binder overflowed its stack here before any of them was reported.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3510N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-VARYING-LEN PIC S9(4).
           05 WS-T OCCURS 1 TO 5 TIMES DEPENDING ON WS-VARYING-LEN
               PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "A" TO WS-T (1)
           DISPLAY WS-VARYING-LEN
           STOP RUN.
      *>--- test
      *> id: pb1261_depending_attributes_and_area
      *> rules: [SR-13.18.38.3-18, SR-13.18.38.3-20, SR-13.18.38.3-21, 1985-SR-VI.5.8.3-7, 1985-SR-VI.5.8.3-8, 1985-SR-VI.5.8.3-9]
      *> accept: [85]
      *>---
      *> kb/Work PB1261 - the OCCURS DEPENDING ON objects ISO 13.18.38.3 ADMITS, beside the
      *> three negatives pb1261-depending-*. SR18: under the GLOBAL record G the counter NG is a
      *> global name (8.4.6.2.2 - its own GLOBAL clause). SR21: under the EXTERNAL record E the
      *> counter NE possesses the external attribute (8.6.3). SR20 over the FD's ONE area (13.18.33.4
      *> GR3 - the 01s are implicit redefinitions of one area): N1 in R2 sits at byte 1, before T's
      *> first byte (2); N3 in R3 sits at byte 7, past R4's last byte (5) - neither lies in its
      *> table's range, so both are legal. Expected values (13.18.38.4 GR8 - the group's size is set
      *> by the counter's current value): G holds NG = 3 occurrences, so MOVE "ABCDE" TO G keeps
      *> ABC; E holds NE = 2, so MOVE "XYZ" TO E keeps XY. Fails if any admitted counter is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1261OK.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "PB1261OK.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1.
           05 H PIC X.
           05 T PIC X OCCURS 1 TO 5 DEPENDING ON N1.
       01 R2.
           05 N1 PIC 9.
       01 R3.
           05 FILLER PIC X(6).
           05 N3 PIC 9.
       01 R4.
           05 T4 PIC X OCCURS 1 TO 5 DEPENDING ON N3.
       WORKING-STORAGE SECTION.
       01 NG PIC 9 VALUE 3 GLOBAL.
       01 G GLOBAL.
           05 TG PIC X OCCURS 1 TO 5 DEPENDING ON NG.
       01 NE PIC 9 EXTERNAL.
       01 E EXTERNAL.
           05 TE PIC X OCCURS 1 TO 5 DEPENDING ON NE.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE "ABCDE" TO G
           MOVE 2 TO NE
           MOVE "XYZ" TO E
           DISPLAY "G=" G " E=" E
           EXIT PROGRAM.
       END PROGRAM PB1261OK.
      *>--- test
      *> id: pb3510-depending-on-the-table-itself
      *> rules: [SR-13.18.38.3-2, SR-13.18.38.3-20]
      *> portable: unverified
      *>---
      *> kb/Work PB3510 - DEPENDING ON names the table's own entry WS-T.
      *> 13.18.38.3 SR2, "Data-name-1 and data-name-2 shall not be
      *> subscripted": WS-T is a table, so a reference to it is subscripted
      *> (COBOL0853, the code this refusal expects - before PB3510 only an
      *> item WITHIN a table drew it, never the table itself); and SR20 - WS-T
      *> occupies the table's own first byte (COBOL0857).
      *> At COBOL-2002 data-name-1 "may be qualified" (13.16.36.2 SR2)
      *> and is subscripted if needed (5.1.3), so WS-T written without
      *> its subscript is refused as a table element reference that
      *> "shall be subscripted" (8.4.1.2.2 SR5), COBOL2270: the 2002
      *> twin is cases/13.16.36@2002-OCCURS-CLAUSE/
      *> pb5658_odo_depending_on_the_table_itself. COBOL0853 is the
      *> refusal at 85, 2014 and 2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3510N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
           05 WS-H.
               10 WS-T OCCURS 1 TO 5 TIMES DEPENDING ON WS-T PIC 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 1 TO WS-T (1)
           DISPLAY WS-G
           STOP RUN.
      *>--- test
      *> id: pb885-occurs-key-subscripted
      *> rules: [SR-13.18.38.3-2, SR-13.18.38.3-5]
      *> portable: unverified
      *>---
      *> AN OCCURS KEY OPERAND IS WRITTEN WITHOUT SUBSCRIPTS (kb/Work PB885's sibling sweep).
      *> ISO/IEC 1989:2023 §2023:13.18.38.3 SR2: "Data-name-1 and data-name-2 shall not be subscripted." and SR5:
      *> "Data-name-2 shall be specified without the subscripting normally required." The KEY capture kept
      *> the base word and dropped the written subscript in silence; it is now the ONE data-name-n screen.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB885OKS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T2.
          05 E2 OCCURS 3 ASCENDING KEY IS K2 (1).
             10 K2 PIC 9.
       PROCEDURE DIVISION.
           DISPLAY T2
           STOP RUN.
      *>--- test
      *> id: l1c20-odo-followed-by-sibling
      *> rules: [SR-13.18.38.3-22]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.38.3 SR22 — an occurs-depending subject followed by
      *> a non-subordinate entry in its record.
      *> "22) The subject of the entry may be followed within that
      *>   record description only by data description entries that
      *>   are subordinate to it."
      *>   OK  §2023:13.18.38.3 SR22  (Syntax rules)
      *> R-TAIL is a sibling of the ODO subject R-TAB, written after
      *> it in the same record: it is not subordinate to R-TAB, so the
      *> record description violates SR22. Every other rule is met:
      *> R-N precedes the table (SR20), is an integer (SR17), and
      *> 0 <= 1 < 5 (SR16). The expected rejection is COBOL0856,
      *> whose meaning is exactly this rule's violation.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C20A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 R-N    PIC 9 VALUE 2.
          05 R-TAB  PIC X OCCURS 1 TO 5 TIMES DEPENDING ON R-N.
          05 R-TAIL PIC X.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY R.
           STOP RUN.
      *>--- test
      *> id: pb1018-occurs-key-not-within-table
      *> rules: [SR-13.18.38.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB1018 - ISO 13.18.38.3 SR3: the first data-name-2 of
      *> the KEY phrase names the OCCURS entry or an entry subordinate
      *> to it. K OF C names no item under E (C is outside the table),
      *> and nothing checked the phrase until a SEARCH ALL read it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1018-NEG-KEY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 ASCENDING KEY IS K OF C INDEXED BY IX.
             10 A.
                15 K PIC 9.
       01 C.
          05 K PIC 9.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "UNREACHABLE".
           STOP RUN.
      *>--- test
      *> id: pb1018_occurs_key_qualified
      *> rules: [SR-13.18.38.3-3, SR-14.9.37.3-8]
      *> accept: [85, 2002]
      *>---
       IDENTIFICATION DIVISION.
      *> kb/Work PB1018 - an OCCURS KEY data-name is resolved WITH its
      *> qualifiers (ISO 13.18.38.3 SR3; 8.4.2.2.3 SR1). The element E
      *> holds two items named K, so KEY IS K OF B names B's K and only
      *> B's; the key used to be captured as the bare word K and looked
      *> up as the FIRST K under the table (A's), which refused this
      *> legal SEARCH ALL (COBOL1965) and would have keyed on A.
      *> B's K ascends 1 2 3 while A's K descends 9 8 7, so a search
      *> keyed on the wrong K finds nothing at all.
       PROGRAM-ID. PB1018-OCCURS-KEY-QUALIFIED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 ASCENDING KEY IS K OF B INDEXED BY IX.
             10 A.
                15 K PIC 9.
             10 B.
                15 K PIC 9.
       01 N PIC 9.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       P0.
           MOVE 9 TO K OF A (1). MOVE 1 TO K OF B (1).
           MOVE 8 TO K OF A (2). MOVE 2 TO K OF B (2).
           MOVE 7 TO K OF A (3). MOVE 3 TO K OF B (3).
           SEARCH ALL E
               AT END DISPLAY "K OF B = 2 NOT-FOUND"
               WHEN K OF B (IX) = 2
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "K OF B = 2 FOUND-AT " N-E
           END-SEARCH.
           SEARCH ALL E
               AT END DISPLAY "K OF B = 8 NOT-FOUND"
               WHEN K OF B (IX) = 8
                   SET N TO IX
                   MOVE N TO N-E
                   DISPLAY "K OF B = 8 FOUND-AT " N-E
           END-SEARCH.
           EXIT PROGRAM.
       END PROGRAM PB1018-OCCURS-KEY-QUALIFIED.
      *>--- test
      *> id: pb1018_table_sort_qualified_keys
      *> rules: [SR-13.18.38.3-3, SR-14.9.40.3-14]
      *> accept: [2002]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
      *> kb/Work PB1018 - the Format-2 table SORT (ISO 14.9.40, COBOL
      *> 2002) resolves every name it is given with its qualifiers:
      *>  - no KEY phrase: the table's own OCCURS KEY IS K OF B (GR21),
      *>  - a written key K OF B / K OF A (SR14 a, 8.4.2.2.3 SR1),
      *>  - the subject data-name-2 E OF G2 (SR13) - E is also in G1.
      *> Each used to take the FIRST same-named item. Elements are
      *> (A.K,B.K) = (7,3) (8,1) (9,2); T displays A.K B.K per element.
       PROGRAM-ID. PB1018-TABLE-SORT-QUALIFIED.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 ASCENDING KEY IS K OF B.
             10 A.
                15 K PIC 9.
             10 B.
                15 K PIC 9.
       01 G1.
          05 E OCCURS 3 PIC 9.
       01 G2.
          05 E OCCURS 3 PIC 9.
       PROCEDURE DIVISION.
       P0.
           MOVE "738192" TO T.
           SORT E OF T.
           DISPLAY "OCCURS KEY K OF B ASC  " T.
           SORT E OF T DESCENDING K OF B.
           DISPLAY "K OF B DESC            " T.
           SORT E OF T ASCENDING K OF A.
           DISPLAY "K OF A ASC             " T.
           MOVE "321" TO G1. MOVE "654" TO G2.
           SORT E OF G2 ASCENDING.
           DISPLAY "G1=" G1 " G2=" G2.
           GOBACK.
       END PROGRAM PB1018-TABLE-SORT-QUALIFIED.
      *>--- test
      *> id: pb3766-contained-capacity-register-beside-global
      *> rules: [SR-13.18.38.3-30, GR-13.18.27.4-2]
      *> accept: [2014]
      *> portable: unverified
      *>---
      *> kb/Work PB3766, review finding R2-1. A contained program's CAPACITY register is not "defined elsewhere in
      *> the source element" because its container happens to define a GLOBAL name of the same spelling.
      *>
      *> THE RULE. ISO/IEC 1989:2023 13.18.38.3 SR30: "Data-name-3 shall not be defined elsewhere in the source
      *> element." The container PB3766CO defines the GLOBAL data-name WCAP and a GLOBAL dynamic table whose
      *> register is KCAP; the contained program PB3766CI is a different source element, and its OCCURS DYNAMIC
      *> entries implicitly define their own WCAP and KCAP (SR30). Where a name is declared in the contained
      *> program, 8.4.6.2.1 3) a) makes the contained program's item the referenced item: "If the name is
      *> declared in source element B, the item in source element B is the referenced item." The compiler
      *> inherited the container's GLOBAL names before the SR30 screen ran and refused the contained program
      *> with COBOL1523.
      *>
      *> DERIVATION OF THE EXPECTED OUTPUT. FROM 3 opens three occurrences (13.18.38.4, Format 4), so the
      *> contained program's own register WCAP holds 3 and DISPLAY shows its nine-digit unsigned binary image,
      *> 0000000003. The container's WCAP is the data item it declared with VALUE 7 and is not touched. The same
      *> holds for KCAP, a register spelled like the register of the container's GLOBAL table (a register of a
      *> GLOBAL record is a global name, 8.4.6.2.2): KCAP is 2 for the container's table TG (FROM 2) and 3 for
      *> the contained table TK (FROM 3), and each program's reference finds the register of the nearest source
      *> element that declares the name: INNER KCAP=0000000003, OUTER KCAP=0000000002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766CO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WCAP PIC 9 GLOBAL VALUE 7.
       01 TG GLOBAL.
          05 EG PIC X OCCURS DYNAMIC CAPACITY IN KCAP FROM 2.
       PROCEDURE DIVISION.
           CALL "PB3766CI"
           DISPLAY "OUTER WCAP=" WCAP
           DISPLAY "OUTER KCAP=" KCAP
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3766CI.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E PIC X OCCURS DYNAMIC CAPACITY IN WCAP FROM 3.
       01 TK.
          05 EK PIC X OCCURS DYNAMIC CAPACITY IN KCAP FROM 3.
       PROCEDURE DIVISION.
           DISPLAY "INNER WCAP=" WCAP
           DISPLAY "INNER KCAP=" KCAP
           EXIT PROGRAM.
       END PROGRAM PB3766CI.
       END PROGRAM PB3766CO.
