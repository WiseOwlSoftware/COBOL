*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1125-inspect-converting-after-twice
*> rules: [FMT-14.9.22.2]
*> portable: unverified
*>---
      *> kb/Work PB1125 - ISO 14.9.22.2 general formats (rendered from the PDF, folio 643-644): the after-before-phrase's choice indicators allow each of BEFORE and AFTER at most once; CONVERTING used a
      *> separate repeatable rule where the last AFTER silently won.
      *> Expected: a syntax error (COBOL2269: the INSPECT statement ends before a phrase its format does not print there) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1125G6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AABCDE".
       01 N PIC 99 VALUE 0.
       01 M PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT X CONVERTING "ABCDEF" TO "abcdef" AFTER "A" AFTER "C"
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb1125-inspect-converting-before-twice
*> rules: [FMT-14.9.22.2]
*> portable: unverified
*>---
      *> kb/Work PB1125 - ISO 14.9.22.2 general formats (rendered from the PDF, folio 643-644): the after-before-phrase's choice indicators allow each of BEFORE and AFTER at most once; CONVERTING used a
      *> separate repeatable rule where the last BEFORE silently won.
      *> Expected: a syntax error (COBOL2269: the INSPECT statement ends before a phrase its format does not print there) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1125G4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AABCDE".
       01 N PIC 99 VALUE 0.
       01 M PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT X CONVERTING "ABCDEF" TO "abcdef" BEFORE "E" BEFORE "C"
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb1125-inspect-replacing-bare-pair-after-characters
*> rules: [FMT-14.9.22.2]
*> portable: unverified
*>---
      *> kb/Work PB1125 - ISO 14.9.22.2 general formats (rendered from the PDF, folio 643-644): a CHARACTERS phrase repeats nothing, so a bare `literal BY literal` pair after it has no governing adjective
      *> (GR16's transitivity belongs to ALL, LEADING and FIRST).
      *> Expected: a syntax error (COBOL2269: the INSPECT statement ends before a phrase its format does not print there) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1125G5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AABCDE".
       01 N PIC 99 VALUE 0.
       01 M PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT X REPLACING CHARACTERS BY "Z" "A" BY "B"
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb1125-inspect-replacing-without-adjective
*> rules: [FMT-14.9.22.2]
*> portable: unverified
*>---
      *> kb/Work PB1125 - ISO 14.9.22.2 general formats (rendered from the PDF, folio 643-644): CHARACTERS, ALL, LEADING and FIRST are required words of the replacing-phrase (one choice, all underlined),
      *> so a pair with no adjective is not a format.
      *> Expected: a syntax error at every edition, COBOL5506 naming the words expected (PB3428).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1125G3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AABCDE".
       01 N PIC 99 VALUE 0.
       01 M PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT X REPLACING "A" BY "Z"
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb1125-inspect-tallying-first-operand-without-adjective
*> rules: [FMT-14.9.22.2]
*> portable: unverified
*>---
      *> kb/Work PB1125 - ISO 14.9.22.2 general formats (rendered from the PDF, folio 643-644): CHARACTERS, ALL and LEADING are required words of the tallying-phrase, so the first operand after FOR
      *> needs its adjective (only the operands AFTER an ALL/LEADING operand are bare).
      *> Expected: a syntax error at every edition, COBOL5506 naming the words expected (PB3428).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1125G2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AABCDE".
       01 N PIC 99 VALUE 0.
       01 M PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT X TALLYING N FOR "A"
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb1125-inspect-tallying-second-for-same-counter
*> rules: [FMT-14.9.22.2]
*> portable: unverified
*>---
      *> kb/Work PB1125 - ISO 14.9.22.2 general formats (rendered from the PDF, folio 643-644): the tallying-phrase prints ONE `identifier-2 FOR` per counter; a second FOR for the same counter is not a
      *> continuation of the phrase (the operands of ALL/LEADING continue, the FOR does not).
      *> Expected: a syntax error (COBOL2269: the INSPECT statement ends before a phrase its format does not print there) at every edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG1125G1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(6) VALUE "AABCDE".
       01 N PIC 99 VALUE 0.
       01 M PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT X TALLYING N FOR ALL "A" FOR ALL "B"
           DISPLAY X
           STOP RUN.
*>--- test
*> id: pb1125_inspect_tallying_next_counter_extent
*> rules: [GR-14.9.22.4-10, FMT-14.9.22.2]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> PB1125 - ISO 14.9.22.2 writes the tallying phrase as
      *>   `identifier-2 FOR ...` repeated, and 14.9.22.4 GR10 makes ALL
      *>   and LEADING transitive only "across the operands that follow
      *>   them". So an identifier followed by FOR - however it is
      *>   written: subscripted, qualified - is the NEXT counter, never one
      *>   more operand of the previous counter.
      *> cite.py --check 14.9.22.4 "Both the ALL and LEADING phrases are
      *>   transitive across the operands that follow them" -> OK
      *>   14.9.22.4 10)
      *> Derivation (S1 = "AAB   "):
      *>   T1 N FOR ALL "A", C(1) FOR ALL "B": N counts the two A, C(1)
      *>      counts the B: N=2, C(1)=1 (CT = 100).
      *>   T2 the same with the qualified counter M OF G: N=2, M=1.
      *>   T3 X="AAB", I FOR ALL "A" (I=1 -> 3), CNT(J) FOR ALL "B" with
      *>      J=1: CNT(1)=1 (T = 10000).
      *>   T4 control, the transitive LEADING list still parses: over
      *>      "SSTAA" the leading S run gives 2; T is not at the first
      *>      eligible position (GR12 b), so it adds nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1125.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S1 PIC X(6).
       01 N PIC 9 VALUE 0.
       01 CT.
          05 C PIC 9 OCCURS 3 VALUE 0.
       01 G.
          05 M PIC 9 VALUE 0.
       01 X PIC X(3) VALUE "AAB".
       01 I PIC 9 VALUE 1.
       01 J PIC 9 VALUE 1.
       01 T.
          05 CNT PIC 9 OCCURS 5 VALUE 0.
       PROCEDURE DIVISION.
           MOVE "AAB" TO S1
           INSPECT S1 TALLYING N FOR ALL "A" C(1) FOR ALL "B"
           DISPLAY "T1 " N " " CT
           MOVE 0 TO N
           INSPECT S1 TALLYING N FOR ALL "A" M OF G FOR ALL "B"
           DISPLAY "T2 " N " " M
           INSPECT X TALLYING I FOR ALL "A" CNT(J) FOR ALL "B"
           DISPLAY "T3 " I " " T
           MOVE 0 TO N
           MOVE "SSTAA" TO S1
           INSPECT S1 TALLYING N FOR LEADING "S" "S" "T"
           DISPLAY "T4 " N
           GOBACK.
END PROGRAM PB1125.
*>--- test
*> id: pb1126_inspect_size_ec
*> rules: [GR-14.9.22.4-14, GR-14.9.22.4-15, GR-14.9.22.4-22]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1126 - ISO 14.9.22.4 GR14, GR15 and GR22 SET EC-RANGE-INSPECT-SIZE.
      *> The exception-condition mechanism (and with it >>TURN, 7.3.25) arrives in 2002, so this is the
      *> introducing edition; the three rules are unchanged text in 2014 and 2023.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> E1  GR14: "The size of literal-3 or the data item referenced by identifier-5 shall be equal to
      *>     the size of literal-1 or the data item referenced by identifier-3. If these sizes are not
      *>     equal, the EC-RANGE-INSPECT-SIZE exception condition is set to exist". P2 is two
      *>     characters, "Q" one => the condition. Table 13 makes it Fatal; the declarative runs and
      *>     RESUME AT NEXT STATEMENT (14.9.33) continues. The replaced content is undefined, so it is
      *>     not displayed. FUNCTION EXCEPTION-STATUS is the name, space-padded to 31 characters.
      *> E2  GR15: "When the CHARACTERS phrase is used, the data item referenced by identifier-5 shall be
      *>     one character in length. If it is not, the EC-RANGE-INSPECT-SIZE exception condition is
      *>     set to exist" - R2 is two characters.
      *> E3  GR22, the CONVERTING twin: F (3) TO T2 (2).
      *> E4  NOT a mismatch: GR14's last sentence sizes a FIGURATIVE literal-3 to identifier-3, so
      *>     REPLACING ALL P2 BY SPACES sets nothing; the declarative does not run and XABX => "X  X".
      *>
      *>   E1=EC-RANGE-INSPECT-SIZE
      *>   E2=EC-RANGE-INSPECT-SIZE
      *>   E3=EC-RANGE-INSPECT-SIZE
      *>   E4=X  X
      *> (each status line padded to 31 characters, trimmed by the comparison)
       >>TURN EC-RANGE-INSPECT-SIZE CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1126INSZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TAG PIC X(2) VALUE SPACES.
       01 S1 PIC X(4) VALUE "XABX".
       01 S2 PIC X(4) VALUE "XABX".
       01 S3 PIC X(6) VALUE "abcdef".
       01 S4 PIC X(4) VALUE "XABX".
       01 P2 PIC X(2) VALUE "AB".
       01 R2 PIC X(2) VALUE "**".
       01 F  PIC X(3) VALUE "abc".
       01 T2 PIC X(2) VALUE "XY".
       PROCEDURE DIVISION.
       DECLARATIVES.
       HSIZE SECTION.
           USE AFTER EXCEPTION CONDITION EC-RANGE-INSPECT-SIZE.
       HSIZE-P.
           DISPLAY TAG "=" FUNCTION EXCEPTION-STATUS.
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       MAIN-P.
           MOVE "E1" TO TAG
           INSPECT S1 REPLACING ALL P2 BY "Q"
           MOVE "E2" TO TAG
           INSPECT S2 REPLACING CHARACTERS BY R2
           MOVE "E3" TO TAG
           INSPECT S3 CONVERTING F TO T2
           MOVE "E4" TO TAG
           INSPECT S4 REPLACING ALL P2 BY SPACES
           DISPLAY "E4=" S4
           GOBACK.
END PROGRAM PB1126INSZ.
*>--- test
*> id: pb1152_inspect_backward_leftmost_match_at_current_position
*> rules: [GR-14.9.22.4-3, GR-14.9.22.4-8, GR-14.9.22.4-9, GR-14.9.22.4-17]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.22.4 GR8 NOTE 2 + Annex D.25 EXAMPLE 5 — INSPECT BACKWARD: the keyword gives the
      *> direction of the SCAN, never of the MATCHING (kb/Work PB1152).
      *> NOTE 2 "The keyword BACKWARD specifies only the direction of the scan, not the direction of the matching. Matching always
      *>   takes place starting at the leftmost character at the current character position" -> OK  §2023:14.9.22.4 GR8  (General rules)
      *> GR8c "if BACKWARD is specified, the character position ... immediately to the left of the leftmost character position that
      *>   participated in the match is now considered to be the leftmost character position" -> OK  §2023:14.9.22.4 GR8  (General rules)
      *> So the current position walks right-to-left and each literal is compared LEFT-to-right from it: a two-character
      *> literal cannot match at the rightmost position (only one character is there), and after a hit the scan resumes ONE
      *> position to the left of the hit's leftmost character, so a later comparison can overlap the hit.
      *> E1 EXAMPLE 5 row 1, ITEM = ABABBCAB (A0 B1 A2 B3 B4 C5 A6 B7):
      *>    COUNT-0 ALL "AB" BEFORE "BC": the rightmost "BC" is at 4..5, region = 6..7.
      *>    COUNT-1 LEADING "B": first cycle is position 7 ('B' matches -> 1); COUNT-2 CHARACTERS AFTER "A" BEFORE "C":
      *>    the rightmost "A" is 6, region 0..5, and the rightmost "C" inside it is 5, so region 6..5 = empty -> 0.
      *>    Shared cycle: at 7 ALL "AB" cannot fit, LEADING "B" hits (1); the scan resumes at 6 where "AB" (6..7) hits (1).
      *>    Annex D.25 prints 1 / 1 / 0 (the reversed-text scan gave 1 / 0 / 0). REPLACING ALL "AB" BY "XY" BEFORE "BC" ->
      *>    ABABBCXY (the LEADING "B" AFTER "D" phrase is never eligible: no "D").
      *> E2 EXAMPLE 5 row 2, ITEM = ABDBABC: COUNT-0 0 (BC at 5..6, region 7..6 empty), COUNT-1 0 (position 6 is 'C'),
      *>    COUNT-2 = 4 (AFTER "A": rightmost A is 4, region 0..3; the only "C" is outside it, so BEFORE is as if absent).
      *>    REPLACING: ALL "AB" region empty; LEADING "B" BY "V" AFTER "D": D at 2, region 0..1, first eligible cycle is 1,
      *>    'B' hits -> V, then 'A' breaks the run -> AVDBABC. (The annex prints "AZDBABC": no phrase of the example produces a
      *>    'Z', a printed erratum — the expected value is derived from the rule text.)
      *> E3 EXAMPLE 5 row 3, ITEM = BCABCABD: COUNT-0 1 (BC at 3..4, region 5..7, "AB" at 5..6), COUNT-1 0 ('D' at 7).
      *>    COUNT-2: AFTER "A" region 0..4, the rightmost "C" inside it is 4, so BEFORE leaves 5..4 = empty -> 0 (the annex
      *>    prints 4, which no reading of GR9 derives — a second printed erratum; adjudicated against the rule text).
      *>    REPLACING ALL "AB" BY "XY" BEFORE "BC" / LEADING "B" BY "V" AFTER "D": the LEADING run hits B at 6 first (V),
      *>    then "AB" at 5..6 hits and, reading the ORIGINAL text, overwrites it -> BCABCXYD, exactly as the annex prints.
      *> E4 ALL "AB" then ALL "B" over "AB": at 1 "AB" cannot fit and "B" hits, at 0 "AB" hits -> 1 and 1 (a pattern-reversing
      *>    scan matched "AB" at the rightmost pair and starved "B": 1 and 0).
      *> E5 FIRST "AB" BY "**" over "ABXAB": the rightmost occurrence encountered (GR17d) -> ABX**.
      *> E6 CONVERTING "AB" TO "XY" AFTER "AB" over "ABCAB": AFTER's first occurrence encountered is the rightmost (3..4);
      *>    region 0..2 -> XYCAB.
      *> E7 "AAA" ALL "AA" BY "XY": at 2 "AA" cannot fit; at 1 it hits (1..2); the scan resumes at 0 where "AA" (0..1) hits
      *>    again — both read the original, the later write wins position 1 -> XYY (forward gives XYA).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1152BK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 ITEM1 PIC X(8) VALUE "ABABBCAB".
       01 ITEM2 PIC X(7) VALUE "ABDBABC".
       01 ITEM3 PIC X(8) VALUE "BCABCABD".
       01 W2 PIC X(2) VALUE "AB".
       01 W5 PIC X(5).
       01 W3 PIC X(3) VALUE "AAA".
       01 C0 PIC 9 VALUE 0.
       01 C1 PIC 9 VALUE 0.
       01 C2 PIC 9 VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT BACKWARD ITEM1 TALLYING
               C0 FOR ALL "AB" BEFORE "BC"
               C1 FOR LEADING "B"
               C2 FOR CHARACTERS AFTER "A" BEFORE "C".
           DISPLAY "E1T=" C0 C1 C2.
           INSPECT BACKWARD ITEM1 REPLACING
               ALL "AB" BY "XY" BEFORE "BC"
               LEADING "B" BY "V" AFTER "D".
           DISPLAY "E1R=" ITEM1.
           MOVE 0 TO C0 C1 C2.
           INSPECT BACKWARD ITEM2 TALLYING
               C0 FOR ALL "AB" BEFORE "BC"
               C1 FOR LEADING "B"
               C2 FOR CHARACTERS AFTER "A" BEFORE "C".
           DISPLAY "E2T=" C0 C1 C2.
           INSPECT BACKWARD ITEM2 REPLACING
               ALL "AB" BY "XY" BEFORE "BC"
               LEADING "B" BY "V" AFTER "D".
           DISPLAY "E2R=" ITEM2.
           MOVE 0 TO C0 C1 C2.
           INSPECT BACKWARD ITEM3 TALLYING
               C0 FOR ALL "AB" BEFORE "BC"
               C1 FOR LEADING "B"
               C2 FOR CHARACTERS AFTER "A" BEFORE "C".
           DISPLAY "E3T=" C0 C1 C2.
           INSPECT BACKWARD ITEM3 REPLACING
               ALL "AB" BY "XY" BEFORE "BC"
               LEADING "B" BY "V" AFTER "D".
           DISPLAY "E3R=" ITEM3.
           MOVE 0 TO C0 C1.
           INSPECT BACKWARD W2 TALLYING C0 FOR ALL "AB" C1 FOR ALL "B".
           DISPLAY "E4=" C0 C1.
           MOVE "ABXAB" TO W5.
           INSPECT BACKWARD W5 REPLACING FIRST "AB" BY "**".
           DISPLAY "E5=" W5.
           MOVE "ABCAB" TO W5.
           INSPECT BACKWARD W5 CONVERTING "AB" TO "XY" AFTER "AB".
           DISPLAY "E6=" W5.
           INSPECT BACKWARD W3 REPLACING ALL "AA" BY "XY".
           DISPLAY "E7=" W3.
           GOBACK.
END PROGRAM PB1152BK.
*>--- test
*> id: pb1128-inspect-national-numeric-edited-mix
*> rules: [GR-14.9.22.4-4]
*> portable: unverified
*>---
      *> kb/Work PB1128 - ISO 8.5.2.1 Table 2 puts a numeric-edited item "(if usage is national)"
      *> in class NATIONAL, so ISO 14.9.22.3 SR4 - "If any of identifier-1, ... literal-1 ...
      *> references an elementary data item or literal of class boolean or national, then all
      *> shall reference a data item or literal of class boolean or national, respectively" -
      *> refuses the alphanumeric literal-1 " " beside it. The class used to be read off the
      *> category alone, which answered "alphanumeric". USAGE NATIONAL arrives in 2002.
      *> Expected: COBOL2306 (character-operand-class-mix).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGPB1128NATNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NE PIC ZZ9 USAGE NATIONAL VALUE N"  5".
       01 C  PIC 99 VALUE 0.
       PROCEDURE DIVISION.
           INSPECT NE TALLYING C FOR ALL " "
           DISPLAY C
           STOP RUN.
*>--- test
*> id: pb2004_dyn_element_character_channels
*> rules: [GR-14.9.22.4-4]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB2004 - an element of a dynamic-capacity table written through a CHARACTER CHANNEL holds the
      *> characters the channel leaves, exactly as a fixed-table occurrence does.
      *> ISO 14.9.22.4 GR4 d): "the original value of the sign is retained upon completion of the INSPECT
      *>   statement"  (cite.py --check 14.9.22.4 -> OK 4) d)). A negative item whose digits all become
      *>   zeros holds a NEGATIVE zero, which no native value carrier holds: the element read back +0.
      *> N1 - a SIGN LEADING SEPARATE member of a group element, -5, REPLACING ALL "5" BY "0" => -000.
      *> N2 - an elementary SIGN TRAILING SEPARATE element, the same replacement => 000-.
      *> N3 - the default overpunched sign, member and elementary element. Its code is implementor-defined
      *>      (13.18.52.4 GR4); this compiler's EBCDIC-style zone writes "}" for a negative zero: 00} 00}.
      *> N4 - an element CREATED by the INSPECT's own receiving reference (8.5.1.9.3), -57, REPLACING ALL "5"
      *>      BY "1" => 017-, capacity 2.
      *> The other character channels into an element (kb/Work PB2004's sibling sweep):
      *> M  - a group MOVE into an elementary numeric element (14.9.25.4 GR4: "treated exactly as if it were an
      *>      alphanumeric to alphanumeric elementary move, except that there is no conversion") => "A B";
      *>      it used to stop the run unit as a Tier-C island.
      *> C  - a BY REFERENCE argument the called program fills from a group (14.2.3 GR8: "as if the formal
      *>      parameter occupies the same storage area as the argument") => "Q Z"; it read back 000.
      *> R  - a reference-modified store into an element (8.4.3.3.4 GR6, the unique data item is alphanumeric):
      *>      123 with position 2 set to "X" => 1X3; it read back 013.
      *>
      *>   N1=-000
      *>   N2=000-
      *>   N3=00} 00}
      *>   N4=0000000002 017-
      *>   M=[A B]
      *>   C=[Q Z]
      *>   R=[1X3]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2004DYN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 DT OCCURS DYNAMIC CAPACITY IN CG FROM 1.
             10 X PIC S9(3) SIGN LEADING SEPARATE.
             10 XO PIC S9(3).
       01 G2.
          05 DN PIC S9(3) SIGN TRAILING SEPARATE
             OCCURS DYNAMIC CAPACITY IN CN FROM 1.
       01 G3.
          05 DP PIC S9(3) OCCURS DYNAMIC CAPACITY IN CP FROM 1.
       01 SG.
          05 SGX PIC X(3) VALUE "A B".
       01 G4.
          05 DQ PIC 9(3) OCCURS DYNAMIC CAPACITY IN CQ FROM 1.
       01 G5.
          05 DR PIC 9(3) OCCURS DYNAMIC CAPACITY IN CR FROM 2.
       PROCEDURE DIVISION.
           MOVE -5 TO X (1) XO (1) DN (1) DP (1).
           INSPECT X (1) REPLACING ALL "5" BY "0".
           INSPECT XO (1) REPLACING ALL "5" BY "0".
           INSPECT DN (1) REPLACING ALL "5" BY "0".
           INSPECT DP (1) REPLACING ALL "5" BY "0".
           DISPLAY "N1=" X (1).
           DISPLAY "N2=" DN (1).
           DISPLAY "N3=" XO (1) " " DP (1).
           MOVE -57 TO DN (2).
           INSPECT DN (2) REPLACING ALL "5" BY "1".
           DISPLAY "N4=" CN " " DN (2).
           MOVE 5 TO DQ (1).
           MOVE SG TO DQ (1).
           DISPLAY "M=[" DQ (1) "]".
           MOVE 7 TO DR (2).
           CALL "PB2004SUB" USING DR (2).
           DISPLAY "C=[" DR (2) "]".
           MOVE 123 TO DR (1).
           MOVE "X" TO DR (1) (2:1).
           DISPLAY "R=[" DR (1) "]".
           GOBACK.
       END PROGRAM PB2004DYN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2004SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SG.
          05 SGX PIC X(3) VALUE "Q Z".
       LINKAGE SECTION.
       01 L PIC 9(3).
       PROCEDURE DIVISION USING L.
           MOVE SG TO L.
           GOBACK.
       END PROGRAM PB2004SUB.
*>--- test
*> id: pb1128_inspect_identifier1_class_store
*> rules: [GR-14.9.22.4-4, GR-14.9.22.4-14, GR-14.9.22.4-20, GR-14.9.22.4-22]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1128 + PB1126 - INSPECT identifier-1's class and store, and the size of a figurative.
      *> The national group and the usage-national numeric-edited item arrive in 2002, so this is the
      *> introducing edition; every leg below is unchanged text in 2014 and 2023.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE SPEC AND NOT FROM A RUN:
      *>
      *> N1  ISO 13.18.29.4 GR2 b): a national group "is treated as though it were an elementary data
      *>     item of usage national ... described with PICTURE N(m)". CONVERTING N"A" TO N"Z" over five
      *>     N"A" positions (14.9.22.4 GR20) => ZZZZZ. Fails if the national positions are stored back
      *>     through the group's BYTE image (ten UTF-16 halves into ten bytes: mojibake).
      *> N2  The same store for REPLACING (GR17 b): ABACA, ALL N"A" BY N"Q" => QBQCQ.
      *> N3  GR1: "For purposes of determining its length, identifier-1 is treated as a sending data
      *>     item". NOD's table depends on NCNT INSIDE the group, so as a SENDING operand it is its
      *>     current extent (13.18.38.4 GR8): with NCNT = 3 the image is N"3AAA"; ALL N"A" BY N"Z"
      *>     makes it N"3ZZZ" and positions 5-6 are not part of the operand, so at NCNT = 5 the group
      *>     reads 5ZZZAA. Fails if the store uses the RECEIVING maximum length (4 positions over 6).
      *> N4  STRING's receiver is the same group-value store (14.9.43.4): STRING N"AB" INTO NG3
      *>     holding N"XXXYY" writes positions 1-2 and leaves the rest => ABXYY.
      *> N5  8.5.2.1 Table 2: numeric-edited "(if usage is national)" is class NATIONAL, and GR4 c)
      *>     inspects it "as though it had been redefined as category national". NE PIC ZZ9 USAGE
      *>     NATIONAL holds N"  5"; TALLYING FOR ALL N" " (legal by 14.9.22.3 SR4) => 02.
      *> N6  14.9.22.3 SR3 bars ALL only from literal-1..literal-4, so literal-5 may be ALL "Q"; GR22
      *>     sizes it to literal-4 and 8.3.3.6.4 GR2 repeats it "character by character":
      *>     ABCDEF CONVERTING "ABC" TO ALL "Q" => QQQDEF; TO ALL "QR" => QRQDEF.
      *> N7  GR14: a figurative literal-3 has "the size of the data item referenced by identifier-3",
      *>     here a function-identifier: FUNCTION UPPER-CASE(P) with P = "ab" is "AB", size 2, so XABX
      *>     REPLACING ALL UPPER-CASE(P) BY SPACES => "X  X". Fails if SPACES stays one character
      *>     (the operand is then skipped: XABX).
      *> N8  GR22, the literal-5 twin: CONVERTING FUNCTION LOWER-CASE(F) TO ZEROS with F = "ABC"
      *>     maps a,b,c to 0 => 000def (not 0bcdef).
      *> N9  GR2: a zero-length identifier-1 (ZG's table at count 0 with no fixed part, 8.5.4) leaves
      *>     identifier-2 "unchanged" and control goes "immediately" to the end of the statement. The
      *>     counter's group holds "7 ", which is not a canonical PIC 99 image; the tallying pass must
      *>     not run at all, so CG still reads "7 " (not "07").
      *>
      *>   N1=ZZZZZ
      *>   N2=QBQCQ
      *>   N3=5ZZZAA
      *>   N4=ABXYY
      *>   N5=02
      *>   N6=QQQDEF QRQDEF
      *>   N7=X  X
      *>   N8=000def
      *>   N9=7
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1128INSP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NG GROUP-USAGE NATIONAL.
          05 NC PIC N OCCURS 5 VALUE N"A".
       01 NG2 GROUP-USAGE NATIONAL.
          05 N2A PIC N(3) VALUE N"ABA".
          05 N2B PIC N(2) VALUE N"CA".
       01 NOD GROUP-USAGE NATIONAL.
          05 NCNT PIC 9.
          05 NDE PIC N OCCURS 1 TO 5 DEPENDING ON NCNT.
       01 NG3 GROUP-USAGE NATIONAL.
          05 N3A PIC N(3) VALUE N"XXX".
          05 N3B PIC N(2) VALUE N"YY".
       01 NE PIC ZZ9 USAGE NATIONAL VALUE N"  5".
       01 C  PIC 99 VALUE 0.
       01 X1 PIC X(6) VALUE "ABCDEF".
       01 X2 PIC X(6) VALUE "ABCDEF".
       01 S1 PIC X(4) VALUE "XABX".
       01 P  PIC X(2) VALUE "ab".
       01 W  PIC X(6) VALUE "abcdef".
       01 F  PIC X(3) VALUE "ABC".
       01 CNT0 PIC 9 VALUE 0.
       01 ZG.
          05 ZE PIC X OCCURS 0 TO 5 DEPENDING ON CNT0.
       01 CG.
          05 C2 PIC 99.
       PROCEDURE DIVISION.
           INSPECT NG CONVERTING N"A" TO N"Z"
           DISPLAY "N1=" NG
           INSPECT NG2 REPLACING ALL N"A" BY N"Q"
           DISPLAY "N2=" NG2
           MOVE 5 TO NCNT
           MOVE N"AAAAA" TO NDE(1) NDE(2) NDE(3) NDE(4) NDE(5)
           MOVE 3 TO NCNT
           INSPECT NOD REPLACING ALL N"A" BY N"Z"
           MOVE 5 TO NCNT
           DISPLAY "N3=" NOD
           STRING N"AB" DELIMITED BY SIZE INTO NG3
           DISPLAY "N4=" NG3
           INSPECT NE TALLYING C FOR ALL N" "
           DISPLAY "N5=" C
           INSPECT X1 CONVERTING "ABC" TO ALL "Q"
           INSPECT X2 CONVERTING "ABC" TO ALL "QR"
           DISPLAY "N6=" X1 " " X2
           INSPECT S1 REPLACING ALL FUNCTION UPPER-CASE(P) BY SPACES
           DISPLAY "N7=" S1
           INSPECT W CONVERTING FUNCTION LOWER-CASE(F) TO ZEROS
           DISPLAY "N8=" W
           MOVE "7 " TO CG
           INSPECT ZG TALLYING C2 FOR CHARACTERS
           DISPLAY "N9=" CG
           GOBACK.
END PROGRAM PB1128INSP.
