      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1279_redefines_within_occurs
      *> rules: [GR-13.18.44.4-1, GR-13.18.44.4-2, 1985-GR-VI.5.10.4-2]
      *> accept: [85]
      *>---
      *> kb/Work PB6904: L7 expected GA(1,1), a Working-Storage item with no
      *> VALUE clause, to hold spaces before anything was stored in it, and
      *> "The initial value of any index data item or any data item not
      *> associated with a VALUE clause is undefined" (§1985:VI.5.2.4 p1):
      *> GnuCOBOL 3.2.0 left it NUL. The program now stores spaces in U first
      *> (MOVE SPACES TO U, the first statement), so the blank GA(1,1) of L7
      *> is what the program put there; no other line of the test changes.
      *> kb/Work PB1279 - an item REDEFINED inside a table. ISO/IEC 1989:2023 section 13.18.44.3 SR5: "However,
      *> data-name-2 may be subordinate to an item whose data description entry contains an OCCURS clause."
      *>   cite.py: OK  13.18.44.3 5)  (Syntax rules)
      *> Section 13.18.44.4 GR1: "Storage association for the subject of the entry starts at the first bit of the
      *> item referenced by data-name-2" - in each occurrence of the enclosing table - and GR2: "the data-name
      *> associated with any of those data description entries may be used to reference that storage area."
      *>   cite.py: OK  13.18.44.4 1) and 2)  (General rules)
      *>
      *> DERIVATION. T holds six elements E(1..2, 1..3), each A PIC X(4) VALUE "wxyz" with a group view B over the
      *> SAME four characters (B1 the first two, B2 the last two as digits). Each element has its own storage.
      *> L1: every element is seeded "wxyz", so A(1,1) and A(2,3) both read wxyz.
      *> L2: MOVE "ab12" TO A(2,3) is seen through B1(2,3) = ab and B2(2,3) = 12; A(1,3) is another element.
      *> L3: MOVE I TO B2(I,J) rewrites only the last two characters of element (I,J): the rows read wx01 x3 and
      *> wx02 x2 and, for the element changed in L2, ab02.
      *> L4: E(2,2) is the group view of one element: wx02. Moving it to E(1,1) copies those four characters, so
      *> A(1,1) = wx02 and B1(1,1) = wx.
      *> L5: reference modification of a view, B1(1,2)(2:1), is the second character of "XXXX": X.
      *> L6: INITIALIZE R(2) sets each alphanumeric A of that row to spaces (the view B is not initialized
      *> separately), so A(2,1) and B1(2,3) are blank.
      *> L7: U.GB1(2) is a six-character view over the group G(2) whose table GA has three two-character cells:
      *> storing 123456 through GB1(2) fills GA(2,1..3) as 12, 34, 56, while GA(1,1) of the other row stays blank.
      *> L8: a table that lies within the redefined group, GA(1,3), shows through GB1(1) as "    ZZ".
      *> L9: the OCCURS DEPENDING table V has its own backing per element: VA is "ab" in both occurrences, and a
      *> numeric store through VB(2) reads back through VA(2) as the two digits 07.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1279RO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 I PIC 9 VALUE 0.
       77 J PIC 9 VALUE 0.
       77 N PIC 9 VALUE 2.
       01 T.
          05 R OCCURS 2.
             10 E OCCURS 3.
                15 A PIC X(4) VALUE "wxyz".
                15 B REDEFINES A.
                   20 B1 PIC X(2).
                   20 B2 PIC 99.
       01 U.
          05 R2 OCCURS 2.
             10 G.
                15 GA PIC X(2) OCCURS 3.
             10 GB REDEFINES G.
                15 GB1 PIC X(6).
       01 V.
          05 RV OCCURS 1 TO 3 DEPENDING ON N.
             10 VA PIC X(2) VALUE "ab".
             10 VB REDEFINES VA PIC 99.
       01  B2-E1 PIC Z9.
       01  VB-E1 PIC Z9.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE SPACES TO U.
           DISPLAY "L1=" A(1, 1) "|" A(2, 3).
           MOVE "ab12" TO A(2, 3).
           MOVE B2 (2, 3) TO B2-E1
           DISPLAY "L2=" B1(2, 3) " " B2-E1 " " A(2, 3) " " A(1, 3).
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 2
               PERFORM VARYING J FROM 1 BY 1 UNTIL J > 3
                   MOVE I TO B2(I, J)
               END-PERFORM
           END-PERFORM.
           DISPLAY "L3=" A(1, 1) A(1, 2) A(1, 3) A(2, 1) A(2, 2)
               A(2, 3).
           DISPLAY "L4a=" E(2, 2).
           MOVE E(2, 2) TO E(1, 1).
           DISPLAY "L4b=" A(1, 1) " " B1(1, 1).
           MOVE "XXXX" TO A(1, 2).
           DISPLAY "L5=" B1(1, 2)(2:1).
           INITIALIZE R(2).
           DISPLAY "L6=[" A(2, 1) "][" B1(2, 3) "]".
           MOVE "123456" TO GB1(2).
           DISPLAY "L7=" GA(2, 1) GA(2, 2) GA(2, 3) "|" GA(1, 1) "|".
           MOVE "ZZ" TO GA(1, 3).
           DISPLAY "L8=" GB1(1).
           DISPLAY "L9a=" VA(1) VA(2).
           MOVE 7 TO VB(2).
           MOVE VB (2) TO VB-E1
           DISPLAY "L9b=" VA(2) VB-E1.
           EXIT PROGRAM.
       END PROGRAM PB1279RO.
      *>--- test
      *> id: redef_sign_views
      *> rules: [GR-13.18.44.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> §2023:13.18.44.4 GR2 - "the data-name associated with any of
      *>   those data description entries may be used to reference
      *>   that storage area". An unsigned view of the storage of a
      *>   signed view is therefore a view of the characters the
      *>   signed MOVE wrote, sign included.
      *> §2023:8.8.4.4.4 GR3n.1.a - NUMERIC is true for a display
      *>   item "if the presence or absence of an operational sign
      *>   in the content of the data item referenced by
      *>   identifier-1 is in agreement with the data description of
      *>   identifier-1". After MOVE -3 TO FS the operational sign is
      *>   present in the position FA shares, and FA is unsigned, so
      *>   FA is NOT NUMERIC. The pair FA/FS and the pair GA/GS (with
      *>   a third, alphanumeric view GX) must answer alike: the
      *>   answer is fixed by the characters, never by whether
      *>   another view exists. After MOVE "0003" TO GX no sign is
      *>   present and GA is NUMERIC with GS = 3. Each leg fails if a
      *>   pair of views is served by one typed field that ignores
      *>   the sign.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. REDEFSIGN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 FA PIC 9(4) VALUE 0.
       01 FS REDEFINES FA PIC S9(4).
       01 GA PIC 9(4) VALUE 0.
       01 GS REDEFINES GA PIC S9(4).
       01 GX REDEFINES GA PIC X(4).
       PROCEDURE DIVISION.
       P0.
           MOVE -3 TO FS.
           IF FA NUMERIC DISPLAY "FA NUMERIC"
              ELSE DISPLAY "FA NOT NUMERIC".
           IF FS = -3 DISPLAY "FS IS -3" ELSE DISPLAY "FS NOT -3".
           MOVE -3 TO GS.
           IF GA NUMERIC DISPLAY "GA NUMERIC"
              ELSE DISPLAY "GA NOT NUMERIC".
           IF GS = -3 DISPLAY "GS IS -3" ELSE DISPLAY "GS NOT -3".
           MOVE "0003" TO GX.
           IF GA NUMERIC DISPLAY "GA NUMERIC" ELSE
              DISPLAY "GA NOT NUMERIC".
           IF GS = 3 DISPLAY "GS IS 3" ELSE DISPLAY "GS NOT 3".
           GOBACK.
       END PROGRAM REDEFSIGN2.
      *>--- test
      *> id: pb4265_csharp_keyword_data_names
      *> rules: [GR-13.18.44.4-2, GR-13.18.27.4-2, GR-8.1.3.2-3]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB4265. Data-names written in lowercase that spell
      *> words some host language reserves (int, double, void, ushort,
      *> sbyte, uint) are ordinary user-defined words: none is a COBOL
      *> reserved word, and case does not distinguish them.
      *> ISO §2023:8.1.3.2 GR3a: "COBOL basic letters appearing elsewhere
      *> within the compilation group are treated in a case-insensitive
      *> manner."
      *>   cite.py --check 8.1.3.2 -> OK §2023:8.1.3.2 GR3a (General rules)
      *> ISO §2023:13.18.44.4 GR2: "When the same storage area is defined by
      *> more than one data description entry, the data-name associated
      *> with any of those data description entries may be used to
      *> reference that storage area."
      *>   cite.py --check 13.18.44.4 -> OK §2023:13.18.44.4 GR2
      *> ISO §2023:13.18.27.4 GR2: "A statement in a program contained
      *> directly or indirectly within a program that describes a
      *> global name may reference that name without describing it
      *> again."
      *>   cite.py --check 13.18.27.4 -> OK §2023:13.18.27.4 GR2
      *> Each REDEFINES changes the category, so both descriptions read
      *> one storage area: double (PIC 9(4)) reads int's "1234" as
      *> 1234 and ushort reads void's "56" as 56 (VIEWS-OK); ADD 1 to
      *> each numeric view leaves "1235" in int and "57" in void. uint
      *> is the GLOBAL numeric view of sbyte's "789": the contained
      *> program reads 789 (GLOBAL-OK) and adds 1, and the container
      *> then sees "790" in sbyte. Only alphanumeric items are
      *> DISPLAYed, whose device form the standard fixes.
      *> Why each leg can fail: the area a redefinition shares is a
      *> member the generated program declares under a name derived
      *> from the data-name; a derivation that is not a valid
      *> identifier for the implementation's own target refuses this
      *> legal program (before PB4265, '_redef_@int'), and a bridge to
      *> the container's GLOBAL storage that names it wrong loses the
      *> contained program's update.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4265K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 int PIC X(4) VALUE "1234".
       01 double REDEFINES int PIC 9(4).
       01 grp.
          05 void PIC X(2) VALUE "56".
          05 ushort REDEFINES void PIC 99.
       01 sbyte PIC X(3) VALUE "789" GLOBAL.
       01 uint REDEFINES sbyte PIC 999 GLOBAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY int " " void.
           IF double = 1234 AND ushort = 56
               DISPLAY "VIEWS-OK"
           END-IF.
           ADD 1 TO double.
           ADD 1 TO ushort.
           DISPLAY int " " void.
           CALL "PB4265KC".
           DISPLAY sbyte.
           GOBACK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4265KC.
       PROCEDURE DIVISION.
       INNER-P.
           IF uint = 789
               DISPLAY "GLOBAL-OK"
           END-IF.
           ADD 1 TO uint.
           EXIT PROGRAM.
       END PROGRAM PB4265KC.
       END PROGRAM PB4265K.
      *>--- test
      *> id: pb2518_redefines_only_redefinitions_between
      *> rules: [SR-13.18.44.3-10, 1985-SR-VI.5.10.3-11]
      *> accept: [85]
      *>---
      *> kb/Work PB2518 - ISO/IEC 1989:2023 section 13.18.44.3 SR10: "The entries giving the new descriptions of the
      *> storage area shall follow the entries defining the area of data-name-2, without intervening entries that
      *> define new storage areas."
      *>   cite.py --check 13.18.44.3 "without intervening entries that define new storage areas" -> OK  10)
      *> SR7 makes several redefinitions of one area each name the entry that originally defined it, so a
      *> redefinition between data-name-2 and the subject is NOT an entry that defines a new storage area, and a
      *> condition-name (level 88) or the subordinates of a redefinition are not entries between them either. The
      *> negative twins are conformance/negative/pb2518-redefines-past-intervening-storage and ...-roots.
      *>
      *> DERIVATION. Group R holds A (four characters, "ABCD"), then the redefinitions B (a group of B1 and B2, two
      *> characters each) and C (two characters), both redefining A, with the 88 AX under A and the subordinates
      *> under B between A and C; D follows them as new storage. The same shape at the roots: W, then W2 and W3.
      *> L1: B1 and B2 are the first and last two characters of A: AB CD.
      *> L2: C starts at the first character of A (13.18.44.4 GR1): AB. The 88 AX is true while A is "ABCD": yes.
      *> L3: MOVE "WXYZ" TO A is seen through B2 as YZ; AX is then false: no. D is its own storage, still Z.
      *> L4: W2 is W's two characters and W3 its first: xy x. MOVE "pq" TO W2 makes W "pq" and W3 "p".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2518OK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
          05 A PIC X(4) VALUE "ABCD".
             88 AX VALUE "ABCD".
          05 B REDEFINES A.
             10 B1 PIC XX.
             10 B2 PIC XX.
          05 C REDEFINES A PIC XX.
          05 D PIC X VALUE "Z".
       01 W PIC XX VALUE "xy".
       01 W2 REDEFINES W PIC XX.
       01 W3 REDEFINES W PIC X.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY "L1=" B1 " " B2
           IF AX
              DISPLAY "L2=" C " yes"
           ELSE
              DISPLAY "L2=" C " no"
           END-IF
           MOVE "WXYZ" TO A
           IF AX
              DISPLAY "L3=" B2 " yes " D
           ELSE
              DISPLAY "L3=" B2 " no " D
           END-IF
           DISPLAY "L4a=" W2 " " W3
           MOVE "pq" TO W2
           DISPLAY "L4b=" W " " W3
           EXIT PROGRAM.
       END PROGRAM PB2518OK.
      *>--- test
      *> id: pb179-redefines-pointer-subject
      *> rules: [SR-13.18.44.3-12]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB179A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC X(8).
       01 WS-P REDEFINES WS-A USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: pb179-redefines-pointer-target
      *> rules: [SR-13.18.44.3-14]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB179B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-P USAGE POINTER.
       01 WS-A REDEFINES WS-P PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
      *>--- test
      *> id: l1c24-redefines-any-length-target
      *> rules: [SR-13.18.44.3-16]
      *> portable: unverified
      *>---
      *> ISO §2023:13.18.44.3 SR16 — REDEFINES naming an ANY LENGTH item
      *> "Data-name-2 shall not be described with the ANY LENGTH
      *> clause."
      *>   cite.py --check 13.18.44.3 "Data-name-2 shall not be
      *>   described with the ANY LENGTH clause."
      *>     -> OK §2023:13.18.44.3 SR16 (Syntax rules)
      *> L1C24B is a contained program; L is a level-1 elementary
      *> linkage item PIC X ANY LENGTH named BY REFERENCE in its
      *> procedure division header (§2023:13.18.2.3 SR1-SR3 satisfied).
      *> M REDEFINES L is otherwise legal: same level 1 (SR2), follows
      *> L directly (SR4, SR10), no OCCURS/VALUE, and SR8 exempts a
      *> level-1 non-EXTERNAL data-name-2. The only violation is SR16.
      *> ANY LENGTH first appears in ISO/IEC 1989:2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24A.
       PROCEDURE DIVISION.
       MAIN-P.
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C24B.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X ANY LENGTH.
       01 M REDEFINES L PIC X.
       PROCEDURE DIVISION USING BY REFERENCE L.
       B-P.
           DISPLAY M.
           GOBACK.
       END PROGRAM L1C24B.
       END PROGRAM L1C24A.
      *>--- test
      *> id: pb1280-redefines-level-77-target
      *> rules: [SR-13.18.44.3-2]
      *> portable: unverified
      *>---
      *> kb/Work PB1280 - SR2 - a level-77 data-name-2 and a level-01 subject (both roots, so name resolution alone cannot tell them apart).
      *>   cite.py --check 13.18.44.3 "The level-numbers of data-name-2 and the subject of the entry shall be identical" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N0.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 A PIC X(4) VALUE "ABCD".
       01 B REDEFINES A PIC X(4).
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb1280-redefines-level-01-file-section
      *> rules: [SR-13.18.44.3-3]
      *> portable: unverified
      *>---
      *> kb/Work PB1280 - SR3 - REDEFINES in a level-1 FILE SECTION entry.
      *>   cite.py --check 13.18.44.3 "This clause shall not be specified in level 1 entries in the file section" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N1.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "pb1280.dat".
       DATA DIVISION.
       FILE SECTION.
       FD F.
       01 R1 PIC X(10).
       01 R2 REDEFINES R1 PIC X(10).
       WORKING-STORAGE SECTION.
       01 W PIC X.
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb1281_redefines_data_name_2_bare
      *> rules: [SR-13.18.44.3-5, SR-13.18.44.3-6, 1985-SR-VI.5.10.3-5, 1985-SR-VI.5.10.3-7]
      *> accept: [85]
      *>---
      *> kb/Work PB1281 - ISO 13.18.44.2 prints REDEFINES data-name-2; 13.18.44.3 SR6 "Data-name-2 shall not be
      *> qualified." and SR5 "data-name-2 may be subordinate to an item whose data description entry contains an
      *> OCCURS clause. In this case, the reference to data-name-2 in the REDEFINES clause shall not be subscripted."
      *> cite.py: OK 13.18.44.3 6) and OK 13.18.44.3 5). NOTE 1: "If data-name-2 is not unique, no ambiguity of
      *> reference exists because of the required placement of the REDEFINES clause."
      *> Expected (from the rules, not measured):
      *>  - B redefines A within EACH occurrence of E (SR5 sentence 2, written unsubscripted): MOVE "ab12" TO A(2)
      *>    makes B1(2) = "ab" and B2(2) = 12; ADD 1 TO B2(2) gives 13 and A(2) reads "ab13".
      *>  - X is not unique (a data item of G and of H); Z REDEFINES X stands in H, so by NOTE 1's placement it
      *>    overlays H's X: Z = "CD", never G's "AB".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W1020HPB1281BARE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T.
          05 E OCCURS 3 TIMES.
             10 A PIC X(4).
             10 B REDEFINES A.
                15 B1 PIC X(2).
                15 B2 PIC 99.
       01 G.
          05 X PIC X(2) VALUE "AB".
       01 H.
          05 X PIC X(2) VALUE "CD".
          05 Z REDEFINES X PIC X(2).
       01  B2-E1 PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ab12" TO A (2).
           ADD 1 TO B2 (2).
           MOVE B2 (2) TO B2-E1
           DISPLAY B1 (2) " " B2-E1 " " A (2).
           DISPLAY Z.
           EXIT PROGRAM.
       END PROGRAM W1020HPB1281BARE.
      *>--- test
      *> id: pb1280-redefines-external-larger
      *> rules: [SR-13.18.44.3-8]
      *> portable: unverified
      *>---
      *> kb/Work PB1280 - SR8 - a level-1 data-name-2 WITH the EXTERNAL clause does not exempt a larger redefiner.
      *>   cite.py --check 13.18.44.3 "The storage area required for the subject of the entry shall not be larger than the storage area required" -> OK
      *> COBOL2739 (redefines-entry-rule; SR8 is COBOL1539, SR10 COBOL1654). The positive twin is
      *> conformance/2002/pb1280_redefines_entry_rules_legal.cob.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1280N4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X(4) EXTERNAL.
       01 B REDEFINES A PIC X(8).
       PROCEDURE DIVISION.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb550-value-in-redefining-entry
      *> rules: [SR-13.18.44.3-9, SR-13.18.63.3-12]
      *> portable: unverified
      *>---
      *> ISO 1989:2023 13.18.63.3 SR12 - "The VALUE clause shall not be specified in a data description entry that
      *> contains a REDEFINES clause or in an entry that is subordinate to an entry containing a REDEFINES clause."
      *> A syntax rule at every edition (Annex E records no change). MEASURED BEFORE: compiled clean and displayed
      *> [AAAA|AAAA] - B's VALUE was silently discarded, because a REDEFINES view never seeds the storage it shares
      *> with its anchor (kb/Work PB550). The subordinate, group-level and format-2 (SR16) spellings are pinned by
      *> ValueClauseScreenTests. (COBOL2406)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB550REDVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R.
           05 A PIC X(4) VALUE "AAAA".
           05 B REDEFINES A PIC X(4) VALUE "ZZZZ".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "[" A "|" B "]"
           STOP RUN.
