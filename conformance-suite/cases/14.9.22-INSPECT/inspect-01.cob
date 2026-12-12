      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1125_inspect_printed_format_shapes
      *> rules: [FMT-14.9.22.2]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> PB1125 - ISO 14.9.22.2 general formats, read from the rendered PDF (folio 643-644): the printed shapes
      *> are the ones the grammar now spells, and every LEGAL shape must still parse and run.
      *>   tallying-phrase : { identifier-2 FOR { CHARACTERS [abp] | ALL { operand [abp] } ... | LEADING { ... } ... } ... } ...
      *>   replacing-phrase: { CHARACTERS BY ri [abp] | ALL { pair [abp] } ... | LEADING { ... } ... | FIRST { ... } ... } ...
      *>   after-before-phrase: AFTER and BEFORE each at most once, either order (the same rule in all four formats)
      *> GR10/GR16: the ALL and LEADING phrases are transitive across the operands that follow them.
      *>   (cite.py --check 14.9.22.4 "Both the ALL and LEADING phrases are transitive across the operands that follow them" -> OK 10)
      *> X = AABBCCAB (A0 A1 B2 B3 C4 C5 A6 B7).
      *> T1 - `ALL "A" "C"`: the bare "C" inherits ALL: 3 A + 2 C = 5.
      *> T2 - a per-operand delimiter on each operand: ALL "B" BEFORE "C" counts B2 B3 (2); the bare "A" AFTER "C"
      *>      counts A6 (1): 3.
      *> T3 - two counters, the second subscript-free: N FOR CHARACTERS BEFORE "B" (AA = 2), M FOR ALL "C" (2).
      *> T4 - a CHARACTERS phrase and an ALL phrase under ONE counter, in ONE shared cycle: CHARACTERS AFTER "C" is
      *>      tried first at 5, 6, 7 (3, taking the B at 7 before ALL "B" sees it), ALL "B" takes B2 B3 (2): 5.
      *> R1 - `ALL "A" BY "Z" ALL "B" BY "Y"`: the second ALL begins a NEW phrase, not the figurative ALL "B": ZZYYCCZY.
      *> R2 - FIRST is transitive: FIRST "B" (B2 -> 1) and the bare FIRST "C" (C4 -> 2): AA1B2CAB.
      *> R3 - CHARACTERS BY "." BEFORE "B" (A0 A1 -> ..) then ALL "C" BY "c": ..BBccAB.
      *> R4 - both delimiters on one operand, BEFORE first: AFTER "A" starts the region at 1, BEFORE "B" ends it at 2:
      *>      only A1 is replaced: AZBBCCAB.
      *> C1 - CONVERTING "ABC" TO "abc": aabbccab.
      *> C2 - CONVERTING "AB" TO "12" BEFORE "C" AFTER "A": region 1..3 (A B B): A122CCAB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1125FMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(8).
       01 N PIC 99 VALUE 0.
       01 M PIC 99 VALUE 0.
       01  N-E PIC Z9.
       01  M-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AABBCCAB" TO X.
           INSPECT X TALLYING N FOR ALL "A" "C".
           MOVE N TO N-E
           DISPLAY "T1=" N-E.
           MOVE 0 TO N.
           INSPECT X TALLYING N FOR ALL "B" BEFORE "C" "A" AFTER "C".
           MOVE N TO N-E
           DISPLAY "T2=" N-E.
           MOVE 0 TO N.
           INSPECT X TALLYING N FOR CHARACTERS BEFORE "B"
                                M FOR ALL "C".
           MOVE N TO N-E
           MOVE M TO M-E
           DISPLAY "T3=" N-E "/" M-E.
           MOVE 0 TO N.
           INSPECT X TALLYING N FOR CHARACTERS AFTER "C" ALL "B".
           MOVE N TO N-E
           DISPLAY "T4=" N-E.
           INSPECT X REPLACING ALL "A" BY "Z" ALL "B" BY "Y".
           DISPLAY "R1=" X.
           MOVE "AABBCCAB" TO X.
           INSPECT X REPLACING FIRST "B" BY "1" "C" BY "2".
           DISPLAY "R2=" X.
           MOVE "AABBCCAB" TO X.
           INSPECT X REPLACING CHARACTERS BY "." BEFORE "B"
                               ALL "C" BY "c".
           DISPLAY "R3=" X.
           MOVE "AABBCCAB" TO X.
           INSPECT X REPLACING ALL "A" BY "Z" BEFORE "B" AFTER "A".
           DISPLAY "R4=" X.
           MOVE "AABBCCAB" TO X.
           INSPECT X CONVERTING "ABC" TO "abc".
           DISPLAY "C1=" X.
           MOVE "AABBCCAB" TO X.
           INSPECT X CONVERTING "AB" TO "12" BEFORE "C" AFTER "A".
           DISPLAY "C2=" X.
           EXIT PROGRAM.
       END PROGRAM PB1125FMT.
      *>--- test
      *> id: l1p5_inspect_general_rules
      *> rules: [GR-14.9.22.4-1, GR-14.9.22.4-5, GR-14.9.22.4-7, GR-14.9.22.4-8, GR-14.9.22.4-9, GR-14.9.22.4-11, GR-14.9.22.4-16]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.22.4 GR1 GR5 GR7 GR8a1 GR9c2 GR11 GR16 — INSPECT
      *> general rules over fixed inputs; every DISPLAY line is keyed
      *> to the rule it pins. Derivations (spec text is the oracle):
      *>
      *> GR1 "For purposes of determining its length, identifier-1 is
      *>   treated as a sending data item." G is an occurs-depending
      *>   group whose object GC lies INSIDE the group, so 13.18.38.4
      *>   GR8b gives a SENDING operand the current extent but a
      *>   RECEIVING operand the maximum length. Storage "5AAAAA",
      *>   then GC=2: the sending image is "2AA".
      *>   G1  TALLYING FOR CHARACTERS over "2AA"          -> 03
      *>   G2  REPLACING ALL "A" BY "B" over "2AA"         -> "2BB"
      *>   G3  GC=1, CONVERTING "AB" TO "yz" over "1B"     -> "1z"
      *>   G2/G3 are shown at the count they were inspected with:
      *>   13.18.38.4 GR7 leaves occurrences beyond the count
      *>   undefined, so a raised count displays nothing derivable.
      *>   G4  refill "5AAAAA", GC=2, BACKWARD REPLACING FIRST "A"
      *>       BY "B": GR17d replaces the rightmost "A" of the
      *>       3-character sending extent (position 3)      -> "2AB"
      *>       (a maximum-length extent would hit position 6 and
      *>       show "2AA")
      *> GR8a1 "If neither LEADING nor FIRST is specified" an ALL
      *>   operand matches wherever the characters are equal.
      *>   A1  "XAXAAX" ALL "A": positions 2,4,5, none leading -> 03
      *>   A2  same, REPLACING ALL "A" BY "b"        -> "XbXbbX"
      *> GR7 "each properly matched occurrence of literal-1 is tallied
      *>   (format 1) or replaced by literal-3 (format 2)".
      *>   P1  "ABCABCAB" ALL "AB": matches at 1,4,7          -> 03
      *>   P2  same, REPLACING ALL "AB" BY "xy"    -> "xyCxyCxy"
      *> GR5 identifier-3..7 act exactly as literal-1..5 with their
      *>   FULL content (a trailing space is a character).
      *>   I1  Q "A A AA", PAT "A " (identifier-3): matches at 1 and 3;
      *>       at 5 "AA" differs; at 6 one character remains     -> 02
      *>   I2  "ABABB " CHARACTERS BEFORE INITIAL DL4 = "B "
      *>       (identifier-4): first "B " at 5-6, region 1-4      -> 04
      *>   I3  Q REPLACING ALL PAT BY REP = "* " (identifier-5)
      *>                                               -> "* * AA"
      *>   I4  Q CONVERTING FR "A " TO TT "a_" (identifier-6/-7)
      *>                                               -> "a_a_aa"
      *> GR11 identifier-2 is not initialized by INSPECT.
      *>   C1  N5 VALUE 5, "AAB" ALL "A" adds 2                -> 07
      *> GR9c2 AFTER (no BACKWARD): eligible from the position right
      *>   of the rightmost character of the first literal-2; none
      *>   found -> "never eligible".
      *>   F1  "AB12CD12EF" CHARACTERS AFTER "12": first "12" at 3-4,
      *>       region 5-10                                        -> 06
      *>   F2  same, ALL "12" AFTER "12": only 7-8 is in region   -> 01
      *>   F3  same, CHARACTERS AFTER "Z": no "Z", never eligible -> 00
      *>   F4  "AAXA" NA FOR ALL "A" AFTER "X", NB FOR ALL "A": an
      *>       ineligible operand does not match, so NB takes 1-2 and
      *>       NA takes 4                                      -> 01 02
      *>   F5  "ABCXABCX" REPLACING ALL "A" BY "*" AFTER "X"
      *>                                             -> "ABCX*BCX"
      *> GR16 ALL/FIRST/LEADING carry to the following operands until
      *>   another one appears (with GR17d for FIRST).
      *>   T1  "ABAB" FIRST "A" BY "X" "B" BY "Y": B is FIRST too, so
      *>       only its leftmost occurrence changes         -> "XYAB"
      *>   T2  "ABCABC" FIRST "A" BY "X" ALL "B" BY "Y" "C" BY "Z": C
      *>       takes ALL (not FIRST); the second A is not the first
      *>                                                -> "XYZAYZ"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1P5INS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GC PIC 9.
          05 GE PIC X OCCURS 1 TO 5 DEPENDING ON GC.
       01 I     PIC 9.
       01 N     PIC 99.
       01 NA    PIC 99.
       01 NB    PIC 99.
       01 N5    PIC 99 VALUE 5.
       01 X1    PIC X(6).
       01 X2    PIC X(8).
       01 X3    PIC X(3).
       01 X4    PIC X(10).
       01 X5    PIC X(4).
       01 X6    PIC X(8).
       01 Q     PIC X(6).
       01 W6    PIC X(6).
       01 PAT   PIC X(2) VALUE "A ".
       01 DL4   PIC X(2) VALUE "B ".
       01 REP   PIC X(2) VALUE "* ".
       01 FR    PIC X(2) VALUE "A ".
       01 TT    PIC X(2) VALUE "a_".
       PROCEDURE DIVISION.
       MAIN.
      *> GR1
           MOVE 5 TO GC.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE "A" TO GE(I)
           END-PERFORM.
           MOVE 2 TO GC.
           MOVE 0 TO N.
           INSPECT G TALLYING N FOR CHARACTERS.
           DISPLAY "G1=" N.
           INSPECT G REPLACING ALL "A" BY "B".
           DISPLAY "G2=[" G "]".
           MOVE 1 TO GC.
           INSPECT G CONVERTING "AB" TO "yz".
           DISPLAY "G3=[" G "]".
           MOVE 5 TO GC.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 5
               MOVE "A" TO GE(I)
           END-PERFORM.
           MOVE 2 TO GC.
           INSPECT BACKWARD G REPLACING FIRST "A" BY "B".
           DISPLAY "G4=[" G "]".
      *> GR8a1
           MOVE "XAXAAX" TO X1.
           MOVE 0 TO N.
           INSPECT X1 TALLYING N FOR ALL "A".
           DISPLAY "A1=" N.
           INSPECT X1 REPLACING ALL "A" BY "b".
           DISPLAY "A2=[" X1 "]".
      *> GR7
           MOVE "ABCABCAB" TO X2.
           MOVE 0 TO N.
           INSPECT X2 TALLYING N FOR ALL "AB".
           DISPLAY "P1=" N.
           INSPECT X2 REPLACING ALL "AB" BY "xy".
           DISPLAY "P2=[" X2 "]".
      *> GR5
           MOVE "A A AA" TO Q.
           MOVE 0 TO N.
           INSPECT Q TALLYING N FOR ALL PAT.
           DISPLAY "I1=" N.
           MOVE "ABABB " TO W6.
           MOVE 0 TO N.
           INSPECT W6 TALLYING N FOR CHARACTERS BEFORE INITIAL DL4.
           DISPLAY "I2=" N.
           INSPECT Q REPLACING ALL PAT BY REP.
           DISPLAY "I3=[" Q "]".
           MOVE "A A AA" TO Q.
           INSPECT Q CONVERTING FR TO TT.
           DISPLAY "I4=[" Q "]".
      *> GR11
           MOVE "AAB" TO X3.
           INSPECT X3 TALLYING N5 FOR ALL "A".
           DISPLAY "C1=" N5.
      *> GR9c2
           MOVE "AB12CD12EF" TO X4.
           MOVE 0 TO N.
           INSPECT X4 TALLYING N FOR CHARACTERS AFTER INITIAL "12".
           DISPLAY "F1=" N.
           MOVE 0 TO N.
           INSPECT X4 TALLYING N FOR ALL "12" AFTER INITIAL "12".
           DISPLAY "F2=" N.
           MOVE 0 TO N.
           INSPECT X4 TALLYING N FOR CHARACTERS AFTER INITIAL "Z".
           DISPLAY "F3=" N.
           MOVE "AAXA" TO X5.
           MOVE 0 TO NA.
           MOVE 0 TO NB.
           INSPECT X5 TALLYING NA FOR ALL "A" AFTER INITIAL "X"
                               NB FOR ALL "A".
           DISPLAY "F4=" NA " " NB.
           MOVE "ABCXABCX" TO X6.
           INSPECT X6 REPLACING ALL "A" BY "*" AFTER INITIAL "X".
           DISPLAY "F5=[" X6 "]".
      *> GR16
           MOVE "ABAB" TO X5.
           INSPECT X5 REPLACING FIRST "A" BY "X" "B" BY "Y".
           DISPLAY "T1=[" X5 "]".
           MOVE "ABCABC" TO W6.
           INSPECT W6 REPLACING FIRST "A" BY "X"
                                ALL "B" BY "Y" "C" BY "Z".
           DISPLAY "T2=[" W6 "]".
           GOBACK.
       END PROGRAM L1P5INS.
      *>--- test
      *> id: pb1907_inspect_format3_counter_overlap
      *> rules: [GR-14.9.22.4-13]
      *> accept: [85]
      *>---
      *> kb/Work PB1907, docs/CONFORMANCE.md D-INS2. ISO 14.9.22.4 GR13
      *> with GR19 and Annex A.2 item 21 d): a FORMAT 3 INSPECT whose
      *> TALLYING counter shares storage with identifier-1 or with a
      *> REPLACING operand. The overlap makes the result undefined:
      *>   cite.py --check 14.9.22.4 "If identifier-1, identifier-3, or
      *>   identifier-4 occupies the same storage area as identifier-2,
      *>   the result of the execution of this statement is undefined,
      *>   even if they are defined by the same data description entry."
      *>   -> OK 14.9.22.4 13)
      *>   cite.py --check 4.4 "A COBOL run unit that allows these
      *>   situations to happen is a conforming run unit" -> OK 4.4 2)
      *> This golden pins a DOCUMENTED IMPLEMENTOR CHOICE. A format 3
      *> statement is executed literally as GR19 words it:
      *>   cite.py --check 14.9.22.4 "A format 3 INSPECT statement is
      *>   interpreted and executed as though two successive INSPECT
      *>   statements specifying the same identifier-1 had been written"
      *>   -> OK 14.9.22.4 19)
      *> Item identification is done once, before the tallying half
      *> (GR19, last sentence). The tallying half then completes with
      *> its counters stored, and the replacing half takes identifier-1
      *> and its operand values as they stand when IT starts - so the
      *> counter's new value is part of the image that is replaced and
      *> stored back, and is seen by an operand. GnuCOBOL 3.2 emits the
      *> two statements separately and gives the same lines (measured).
      *> EXPECTED:
      *>   F3A  G5 = T(0)+"AAA", TALLYING T FOR ALL "A" REPLACING ALL
      *>        "A" BY "B": the tally stores T=3 ("3AAA"), the
      *>        replacing half turns "3AAA" into "3BBB"      [3BBB]
      *>   F3B  T = "A0A1", C = 0, TALLYING C FOR ALL "A" REPLACING ALL
      *>        C BY "Z": C becomes 2 and the replacing pattern C is
      *>        then "2", which T does not contain       [A0A1|2]
      *>   F3C  the counter is in a REDEFINES of identifier-1's
      *>        record, over a different part (S2RT is S2T, the INSPECT
      *>        item is S2D = "AAXA"): the compiler cannot prove that,
      *>        so it re-reads the image; nothing changes. T=3 and the
      *>        three "A" become "Z"                       [3ZZXZ]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907I3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G5.
          05 G5T PIC 9 VALUE 0.
          05 G5D PIC X(3) VALUE "AAA".
       01 T    PIC X(4) VALUE "A0A1".
       01 C    PIC 9 VALUE 0.
       01 S2.
          05 S2T PIC 9 VALUE 0.
          05 S2D PIC X(4) VALUE "AAXA".
       01 S2R REDEFINES S2.
          05 S2RT PIC 9.
          05 S2RD PIC X(4).
       01  C-E PIC X.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT G5 TALLYING G5T FOR ALL "A"
                      REPLACING ALL "A" BY "B"
           DISPLAY "F3A=[" G5 "]"
           INSPECT T TALLYING C FOR ALL "A" REPLACING ALL C BY "Z"
           MOVE C TO C-E
           DISPLAY "F3B=[" T "|" C-E "]"
           INSPECT S2D TALLYING S2RT FOR ALL "A"
                      REPLACING ALL "A" BY "Z"
           DISPLAY "F3C=[" S2 "]"
           EXIT PROGRAM.
       END PROGRAM PB1907I3.
      *>--- test
      *> id: pb1907_inspect_tally_overlap
      *> rules: [GR-14.9.22.4-13]
      *> accept: [85]
      *>---
      *> kb/Work PB1907, docs/CONFORMANCE.md D-INS1. ISO 14.9.22.4 GR13
      *> and Annex A.2 item 21 d): what WiseOwl COBOL does when
      *> identifier-1, identifier-3 or identifier-4 of an INSPECT
      *> TALLYING occupies the same storage as a counter (identifier-2).
      *> The standard leaves the result undefined:
      *>   cite.py --check 14.9.22.4 "If identifier-1, identifier-3, or
      *>   identifier-4 occupies the same storage area as identifier-2,
      *>   the result of the execution of this statement is undefined,
      *>   even if they are defined by the same data description entry."
      *>   -> OK 14.9.22.4 13)
      *>   cite.py --check A.2 "occupies the same storage area as the
      *>   TALLYING identifier" -> OK A.2 21) d)
      *>   cite.py --check 4.4 "A COBOL run unit that allows these
      *>   situations to happen is a conforming run unit" -> OK 4.4 2)
      *> So this golden pins a DOCUMENTED IMPLEMENTOR CHOICE, not a
      *> result the standard defines. The choice (GnuCOBOL 3.2,
      *> measured, CLAUDE.md rule 1): each TALLYING operand takes its
      *> count from the statement's state AFTER the operands before it
      *> stored theirs, so the counter's new value is visible to the
      *> image, to a later operand's pattern, and to its BEFORE/AFTER
      *> delimiter. GR11 still ADDS each count to its counter.
      *> A statement whose counters can overlap nothing it reads is
      *> not affected: it stays the one shared comparison cycle of
      *> GR8 (control lines C1 and C2).
      *> EXPECTED:
      *>   D1  G1 = T(0)+"AAAAA", TALLYING T FOR ALL "A": one operand,
      *>       its count (5) is stored after the scan        [5AAAAA]
      *>   D2  G2 = T(0)+"1A1A1", T FOR ALL "A" T FOR ALL "2": the
      *>       first operand counts two "A" and stores T=2; the second
      *>       sees "21A1A1", counts the "2" in T itself -> T=3
      *>                                                    [31A1A1]
      *>   D3  T3 = "1A2B2", C3 = 1, C3 FOR ALL "A" C3 FOR ALL C3:
      *>       one "A" -> C3=2; the pattern C3 is now "2" and matches
      *>       twice -> C3=4                                    [4]
      *>   D4  one operand, the counter is the INSPECT item: C4 = 11,
      *>       two "1" -> 11+2                                 [13]
      *>   D5  T6 = "AB1AB2", C6 = 1, C6 FOR ALL "A" C6 FOR CHARACTERS
      *>       BEFORE C6: two "A" -> C6=3; BEFORE "3" is absent, so
      *>       the region is the whole image and CHARACTERS counts the
      *>       four characters the "A" operand did not consume
      *>       -> 3+4                                           [7]
      *>   RM  reference-modified: G7 = T(0)+"AA", INSPECT G7(1:3)
      *>       TALLYING T FOR ALL "A" T FOR ALL "2": "0AA" -> T=2,
      *>       then "2AA" -> T=3                              [3AA]
      *>   C1  counters in separate records overlap nothing: the ONE
      *>       cycle of GR8 runs, ALL "BC" is tried first at each
      *>       position and fails, ALL "AB" matches at 1 and 4:
      *>       BC=0 AB=2 (ISO 14.9.22.4 GR8 a), b))        [ 0, 2]
      *>   C2  the counter is in a REDEFINES of the INSPECT item's
      *>       record, so the compiler cannot prove it disjoint, but
      *>       it sits over a different part: S2RT is S2T, S2D is
      *>       "AAXA". Re-running the cycle changes nothing:
      *>       3 "A" then 1 "X" -> 4                        [4AAXA]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907IT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 G1T PIC 9 VALUE 0.
          05 G1D PIC X(5) VALUE "AAAAA".
       01 G2.
          05 G2T PIC 9 VALUE 0.
          05 G2D PIC X(5) VALUE "1A1A1".
       01 T3   PIC X(5) VALUE "1A2B2".
       01 C3   PIC 9 VALUE 1.
       01 C4   PIC 99 VALUE 11.
       01 T6   PIC X(6) VALUE "AB1AB2".
       01 C6   PIC 9 VALUE 1.
       01 G7.
          05 G7T PIC 9 VALUE 0.
          05 G7D PIC X(2) VALUE "AA".
       01 T8   PIC X(6) VALUE "ABCABC".
       01 C8A  PIC 99 VALUE 0.
       01 C8B  PIC 99 VALUE 0.
       01 S2.
          05 S2T PIC 9 VALUE 0.
          05 S2D PIC X(4) VALUE "AAXA".
       01 S2R REDEFINES S2.
          05 S2RT PIC 9.
          05 S2RD PIC X(4).
       01  C3-E PIC X.
       01  C4-E PIC Z9.
       01  C6-E PIC X.
       01  C8A-E PIC Z9.
       01  C8B-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           INSPECT G1 TALLYING G1T FOR ALL "A"
           DISPLAY "D1=[" G1 "]"
           INSPECT G2 TALLYING G2T FOR ALL "A" G2T FOR ALL "2"
           DISPLAY "D2=[" G2 "]"
           INSPECT T3 TALLYING C3 FOR ALL "A" C3 FOR ALL C3
           MOVE C3 TO C3-E
           DISPLAY "D3=[" C3-E "]"
           INSPECT C4 TALLYING C4 FOR ALL "1"
           MOVE C4 TO C4-E
           DISPLAY "D4=[" C4-E "]"
           INSPECT T6 TALLYING C6 FOR ALL "A" C6 FOR CHARACTERS
                      BEFORE C6
           MOVE C6 TO C6-E
           DISPLAY "D5=[" C6-E "]"
           INSPECT G7(1:3) TALLYING G7T FOR ALL "A" G7T FOR ALL "2"
           DISPLAY "RM=[" G7 "]"
           INSPECT T8 TALLYING C8A FOR ALL "BC" C8B FOR ALL "AB"
           MOVE C8A TO C8A-E
           MOVE C8B TO C8B-E
           DISPLAY "C1=[" C8A-E "," C8B-E "]"
           INSPECT S2D TALLYING S2RT FOR ALL "A" S2RT FOR ALL "X"
           DISPLAY "C2=[" S2 "]"
           EXIT PROGRAM.
       END PROGRAM PB1907IT.
      *>--- test
      *> id: pb1907_inspect_replacing_overlap
      *> rules: [GR-14.9.22.4-18, 1985-GR-VI.6.18.4-16]
      *> accept: [85]
      *>---
      *> kb/Work PB1907, docs/CONFORMANCE.md D-INS3. ISO 14.9.22.4 GR18
      *> and Annex A.2 item 21 e): an INSPECT REPLACING whose pattern,
      *> replacement or BEFORE/AFTER identifier occupies the same
      *> storage as identifier-1. The standard leaves the result
      *> undefined:
      *>   cite.py --check 14.9.22.4 "If identifier-3, identifier-4, or
      *>   identifier-5 occupies the same storage area as identifier-1,
      *>   the result of the execution of this statement is undefined,
      *>   even if they are defined by the same data description entry."
      *>   -> OK 14.9.22.4 18)
      *>   cite.py --check A.2 "occupies the same storage area as the
      *>   INSPECT identifier" -> OK A.2 21) e)
      *>   cite.py --check 4.4 "A COBOL run unit that allows these
      *>   situations to happen is a conforming run unit" -> OK 4.4 2)
      *> This golden pins a DOCUMENTED IMPLEMENTOR CHOICE (GnuCOBOL 3.2,
      *> measured): identifier-1's image and every operand value are
      *> taken when the REPLACING pass starts (GR6 item identification;
      *> GR9 fixes each BEFORE/AFTER region before the first cycle);
      *> the comparison cycle matches that image, and the one store at
      *> the end of the statement is the only write. An operand
      *> therefore never observes a replacement made by its own
      *> statement.
      *> EXPECTED (X1 = "QS", X2 = "AB", X3 = "AQQA", R4 = "ABAB" with
      *> R4P its characters 3-4, X9 = "AQAB"):
      *>   E1  ALL "Q" BY "R", ALL "S" BY X1(1:1): the replacement
      *>       X1(1:1) is "Q" as read at the start      [RQ]
      *>   E2  ALL X2 BY "BA": the pattern is "AB"      [BA]
      *>   E3  ALL "A" BY "Z", CHARACTERS BY "*" BEFORE X3(1:1): the
      *>       delimiter is "A" as read at the start, its first
      *>       occurrence is position 1, so CHARACTERS has an empty
      *>       region; ALL "A" is unrestricted         [ZQQZ]
      *>   E4  ALL R4P BY "XY": R4P is "AB", both occurrences are
      *>       replaced from the original image       [XYXY]
      *>   E5  ALL "A" BY "B", FIRST "B" BY X9(1:1): "A" -> "B" at 1
      *>       and 3 matching the original; FIRST "B" is the "B" at 4
      *>       of the original, replaced by X9(1:1) read at the start,
      *>       "A"                                    [BQBA]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907IR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X1   PIC X(2) VALUE "QS".
       01 X2   PIC X(2) VALUE "AB".
       01 X3   PIC X(4) VALUE "AQQA".
       01 R4.
          05 R4A PIC X(4) VALUE "ABAB".
       01 R4R REDEFINES R4.
          05 FILLER PIC X(2).
          05 R4P PIC X(2).
       01 X9   PIC X(4) VALUE "AQAB".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT X1 REPLACING ALL "Q" BY "R" ALL "S" BY X1(1:1)
           DISPLAY "E1=[" X1 "]"
           INSPECT X2 REPLACING ALL X2 BY "BA"
           DISPLAY "E2=[" X2 "]"
           INSPECT X3 REPLACING ALL "A" BY "Z"
                      CHARACTERS BY "*" BEFORE X3(1:1)
           DISPLAY "E3=[" X3 "]"
           INSPECT R4 REPLACING ALL R4P BY "XY"
           DISPLAY "E4=[" R4 "]"
           INSPECT X9 REPLACING ALL "A" BY "B" FIRST "B" BY X9(1:1)
           DISPLAY "E5=[" X9 "]"
           EXIT PROGRAM.
       END PROGRAM PB1907IR.
      *>--- test
      *> id: pb5119_format3_odo_forms
      *> rules: [GR-14.9.22.4-19]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5119 review R1-1 - every FORM of a format 3 INSPECT's identifier-1 whose identification reads an
      *> OCCURS DEPENDING ON object that its own TALLYING counter changes, not only the plain occurs-depending group
      *> (pb5119_format3_odo_length).
      *>
      *> §2023:14.9.22.4 GR19 (checked with scripts/spec/cite.py --check): "Item identification of any identifier in the
      *> format 2 statement is done only once before executing the format 1 statement".  §2023:14.6.4 (checked) makes
      *> step 6, "length evaluation for an occurs-depending group item", part of item identification, before step 7,
      *> reference modification, so an omitted ref-mod length runs to the end of the group AS IDENTIFIED.
      *> §2023:13.18.38.4 GR7 (checked) tests data-name-1's bounds "At the time the subject of entry is referenced",
      *> which for identifier-1 is its identification.  The 2002 text says the same (§2002:14.8.21.3 GR18, §2002:14.5.4
      *> step 6, checked).  N is a TALLYING counter and the DEPENDING ON object; each line DISPLAYs N after the
      *> statement and the record read at its maximum length.  (At --std 85: pb5119_format3_odo_forms_1985.)
      *>
      *> L1 G (2:):   N = 3, G = "ABA", G (2:) = "BA", one A: N = 4; "BA" becomes "ZZ": HAZZBAB.
      *> L2 R (2:):   N = 3, R = "HABA", R (2:) = "ABA", two A: N = 5; "ZZZ": HZZZBAB.
      *> L3 T2 (1:):  N = 1, T2 = "AB" (one occurrence of EG), one A: N = 2; "ZZ": HZZABAB.
      *> L4 G (2:2):  N = 3, G (2:2) = "BA", one A: N = 4; "ZZ": HAZZBAB.
      *> L5 EG (1):   N = 1, EG (1) = "AB", one A: N = 2; "ZZ": HZZABAB.
      *> L6 EG (1) under >>TURN EC-BOUND-ODO CHECKING ON, the table at its maximum: N = 3, EG (1) = "AA", two A: N = 5,
      *>     past integer-2 (3).  N was 3, within the bounds, when EG (1) was identified, and it is identified only once,
      *>     so no EC-BOUND-ODO is raised: "ZZ", HZZAAAA.
       >>TURN EC-BOUND-ODO CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5119FORMS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9.
       01  R.
           05  H  PIC X.
           05  G.
               10  E  PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       01  R2.
           05  H2 PIC X.
           05  T2.
               10  EG OCCURS 1 TO 3 TIMES DEPENDING ON N.
                   15  EA PIC X.
                   15  EB PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 6 TO N. MOVE "HABABAB" TO R. MOVE 3 TO N.
           INSPECT G (2:) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           DISPLAY "L1 " N.
           MOVE 6 TO N. DISPLAY "L1 " R.
           MOVE "HABABAB" TO R. MOVE 3 TO N.
           INSPECT R (2:) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           DISPLAY "L2 " N.
           MOVE 6 TO N. DISPLAY "L2 " R.
           MOVE 3 TO N. MOVE "HABABAB" TO R2. MOVE 1 TO N.
           INSPECT T2 (1:) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           DISPLAY "L3 " N.
           MOVE 3 TO N. DISPLAY "L3 " R2.
           MOVE 6 TO N. MOVE "HABABAB" TO R. MOVE 3 TO N.
           INSPECT G (2:2) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           DISPLAY "L4 " N.
           MOVE 6 TO N. DISPLAY "L4 " R.
           MOVE 3 TO N. MOVE "HABABAB" TO R2. MOVE 1 TO N.
           INSPECT EG (1) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           DISPLAY "L5 " N.
           MOVE 3 TO N. DISPLAY "L5 " R2.
           MOVE 3 TO N. MOVE "HAAAAAA" TO R2.
           INSPECT EG (1) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           DISPLAY "L6 " N.
           MOVE 3 TO N. DISPLAY "L6 " R2.
           GOBACK.
       END PROGRAM PB5119FORMS.
      *>--- test
      *> id: pb5119_format3_odo_forms_1985
      *> rules: [GR-14.9.22.4-19]
      *> accept: [85]
      *>---
      *> kb/Work PB5119 review R1-1 - every FORM of a format 3 INSPECT's identifier-1 whose length depends on an OCCURS
      *> DEPENDING ON object that its own TALLYING counter changes, at COBOL-85.
      *>
      *> §1985:VI.6.18.4 GR17 (checked with scripts/spec/cite.py --check): a format 3 INSPECT "is interpreted and executed
      *> as though two successive INSPECT statements", and only "Subscripting associated with any identifier in the format 2
      *> statement is evaluated only once before executing the format 1 statement".  §1985:VI.6.18.4 GR1 sizes identifier-1
      *> as a sending item, and §1985:VI.5.8.4 GR3 a (both checked) takes "the value of the data item referenced by
      *> data-name-1 at the start of the operation", so the REPLACING statement, the second of the two, reads N at ITS
      *> start, after TALLYING raised it, and an omitted reference-modification length runs to the end of the group at
      *> that length.  (From COBOL-2002 the length is identified once: pb5119_format3_odo_forms.)
      *>
      *> L1 G (2:):   N = 3, G (2:) = "BA", one A: N = 4.  REPLACING: G = "ABAB", G (2:) = "BAB": "ZZZ": HAZZZAB.
      *> L2 R (2:):   N = 3, R (2:) = "ABA", two A: N = 5.  REPLACING: R = "HABABA", R (2:) = "ABABA": HZZZZZB.
      *> L3 T2 (1:):  N = 1, T2 = "AB", one A: N = 2.  REPLACING: T2 = "ABAB": HZZZZAB.
      *> L4 G (2:2):  N = 3, G (2:2) = "BA", one A: N = 4.  REPLACING: G (2:2) of "ABAB" is still "BA": HAZZBAB.
      *> L5 EG (1):   N = 1, EG (1) = "AB", one A: N = 2.  REPLACING: EG (1) is "AB" at any N: HZZABAB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5119FORMS85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9.
       01  R.
           05  H  PIC X.
           05  G.
               10  E  PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       01  R2.
           05  H2 PIC X.
           05  T2.
               10  EG OCCURS 1 TO 3 TIMES DEPENDING ON N.
                   15  EA PIC X.
                   15  EB PIC X.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 6 TO N. MOVE "HABABAB" TO R. MOVE 3 TO N.
           INSPECT G (2:) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "L1 " N-E.
           MOVE 6 TO N. DISPLAY "L1 " R.
           MOVE "HABABAB" TO R. MOVE 3 TO N.
           INSPECT R (2:) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "L2 " N-E.
           MOVE 6 TO N. DISPLAY "L2 " R.
           MOVE 3 TO N. MOVE "HABABAB" TO R2. MOVE 1 TO N.
           INSPECT T2 (1:) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "L3 " N-E.
           MOVE 3 TO N. DISPLAY "L3 " R2.
           MOVE 6 TO N. MOVE "HABABAB" TO R. MOVE 3 TO N.
           INSPECT G (2:2) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "L4 " N-E.
           MOVE 6 TO N. DISPLAY "L4 " R.
           MOVE 3 TO N. MOVE "HABABAB" TO R2. MOVE 1 TO N.
           INSPECT EG (1) TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "L5 " N-E.
           MOVE 3 TO N. DISPLAY "L5 " R2.
           EXIT PROGRAM.
       END PROGRAM PB5119FORMS85.
      *>--- test
      *> id: pb5119_format3_odo_length
      *> rules: [GR-14.9.22.4-19]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5119 - a format 3 INSPECT of an OCCURS DEPENDING ON group whose TALLYING changes the DEPENDING ON item.
      *>
      *> §2023:14.9.22.4 GR19 (checked with scripts/spec/cite.py --check): a format 3 INSPECT "is interpreted and executed
      *> as though two successive INSPECT statements", and "Item identification of any identifier in the format 2
      *> statement is done only once before executing the format 1 statement".  §2023:14.6.4 step 6 (checked) lists
      *> "length evaluation for an occurs-depending group item" among the item identification steps; the 2002 text
      *> (§2002:14.8.21.3 GR18, §2002:14.5.4 step 6) says the same of a variable-length data item.  So the REPLACING half
      *> works over the length identifier-1 had when the statement began, 3, whatever TALLYING did to N.
      *> (At --std 85 the length is read at the start of each successive statement: pb5119_format3_odo_length_1985.)
      *>
      *> L1: N = 3, G = "ABABAB" (stored at N = 6).  TALLYING counts the A of the 3 characters "ABA": 2, so N = 3 + 2 = 5.
      *>     REPLACING CHARACTERS BY "Z" covers the 3 identified characters: "ZZZ" and positions 4 and 5 keep "BA".
      *>     LENGTH 5 ZZZBA.  Read at its maximum (N = 6) the group is "ZZZBAB".
      *> L2 (control, the counter is no DEPENDING ON object): "ABABAB" at N = 3, TALLYING C FOR ALL "A" REPLACING ALL
      *>     "B" BY "Y": C = 2, "AYA" and the rest unchanged: CONTROL 02 AYABAB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5119ODO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9.
       01  C   PIC 99 VALUE 0.
       01  G.
           05  E  PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 6 TO N.
           MOVE "ABABAB" TO G.
           MOVE 3 TO N.
           INSPECT G TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           DISPLAY "LENGTH " N " " G.
           MOVE 6 TO N.
           DISPLAY "FULL " G.
           MOVE "ABABAB" TO G.
           MOVE 3 TO N.
           INSPECT G TALLYING C FOR ALL "A"
               REPLACING ALL "B" BY "Y".
           MOVE 6 TO N.
           DISPLAY "CONTROL " C " " G.
           GOBACK.
       END PROGRAM PB5119ODO.
      *>--- test
      *> id: pb5119_format3_odo_length_1985
      *> rules: [GR-14.9.22.4-19]
      *> accept: [85]
      *>---
      *> kb/Work PB5119 - a format 3 INSPECT of an OCCURS DEPENDING ON group whose TALLYING changes the DEPENDING ON item,
      *> at COBOL-85.
      *>
      *> §1985:VI.6.18.4 GR17 (checked with scripts/spec/cite.py --check): a format 3 INSPECT "is interpreted and executed
      *> as though two successive INSPECT statements", and only "Subscripting associated with any identifier in the format 2
      *> statement is evaluated only once before executing the format 1 statement" - the length of the group is not named.
      *> §1985:VI.6.18.4 GR1 sizes identifier-1 as a sending item and §1985:VI.5.8.4 GR3 (both checked) uses "the value of
      *> the data item referenced by data-name-1 at the start of the operation", so the REPLACING statement, the second of
      *> the two, reads N at ITS start, after TALLYING raised it.  (From COBOL-2002 item identification, length included, is
      *> done once for the whole statement: pb5119_format3_odo_length.)
      *>
      *> L1: N = 3, G = "ABABAB" (stored at N = 6).  TALLYING counts the A of the 3 characters "ABA": 2, so N = 5.
      *>     REPLACING CHARACTERS BY "Z" then covers the 5 characters of the group: LENGTH 5 ZZZZZ.  Read at its maximum
      *>     (N = 6) the group is "ZZZZZB" (position 6 was never touched).
      *> L2 (control, the counter is no DEPENDING ON object): "ABABAB" at N = 3, TALLYING C FOR ALL "A" REPLACING ALL
      *>     "B" BY "Y": C = 2, "AYA" and the rest unchanged: CONTROL  2 AYABAB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5119ODO85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  N   PIC 9.
       01  C   PIC 99 VALUE 0.
       01  G.
           05  E  PIC X OCCURS 1 TO 6 TIMES DEPENDING ON N.
       01  N-E PIC X.
       01  C-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 6 TO N.
           MOVE "ABABAB" TO G.
           MOVE 3 TO N.
           INSPECT G TALLYING N FOR ALL "A"
               REPLACING CHARACTERS BY "Z".
           MOVE N TO N-E
           DISPLAY "LENGTH " N-E " " G.
           MOVE 6 TO N.
           DISPLAY "FULL " G.
           MOVE "ABABAB" TO G.
           MOVE 3 TO N.
           INSPECT G TALLYING C FOR ALL "A"
               REPLACING ALL "B" BY "Y".
           MOVE 6 TO N.
           MOVE C TO C-E
           DISPLAY "CONTROL " C-E " " G.
           EXIT PROGRAM.
       END PROGRAM PB5119ODO85.
      *>--- test
      *> id: pb1907_inspect_converting_overlap
      *> rules: [GR-14.9.22.4-21, 1985-GR-VI.6.18.4-19]
      *> accept: [85]
      *>---
      *> kb/Work PB1907, docs/CONFORMANCE.md D-INS4. ISO 14.9.22.4 GR21
      *> and Annex A.2 item 21 f): an INSPECT CONVERTING whose
      *> from-set, to-set or BEFORE/AFTER identifier occupies the same
      *> storage as identifier-1. The standard leaves the result
      *> undefined:
      *>   cite.py --check 14.9.22.4 "If identifier-4, identifier-6, or
      *>   identifier-7 occupies the same storage area as identifier-1,
      *>   the result of the execution of this statement is undefined,
      *>   even if they are defined by the same data description entry."
      *>   -> OK 14.9.22.4 21)
      *>   cite.py --check A.2 "the CONVERTING identifier, TO
      *>   identifier, AFTER identifier, or BEFORE identifier occupies
      *>   the same storage area as the INSPECT identifier"
      *>   -> OK A.2 21) f)
      *>   cite.py --check 4.4 "A COBOL run unit that allows these
      *>   situations to happen is a conforming run unit" -> OK 4.4 2)
      *> This golden pins a DOCUMENTED IMPLEMENTOR CHOICE (GnuCOBOL 3.2,
      *> measured): the from-set, the to-set and the BEFORE/AFTER
      *> values are taken when the statement starts, the conversion
      *> reads identifier-1's image from that moment and the one store
      *> at the end is the only write, so a set never observes a
      *> conversion made by its own statement. Where a character is
      *> repeated in the from-set the first occurrence decides (GR23).
      *> EXPECTED (X5 = "ABCA", X6 = "ABBA", X7 = "ABAB", X8 = "ABBA"):
      *>   F1  CONVERTING X5 TO "WXYZ": the from-set is "ABCA", so
      *>       A->W B->X C->Y, the second A is ignored   [WXYW]
      *>   F2  CONVERTING "AB" TO X6(3:2): the to-set is "BA"
      *>       -> A->B B->A                             [BAAB]
      *>   F3  CONVERTING "AB" TO "BA" AFTER X7(1:1): the delimiter is
      *>       "A", the region starts after the first one: "BAB" ->
      *>       "ABA", so "A" + "ABA"                    [AABA]
      *>   F4  CONVERTING X8(2:2) TO "XY": the from-set is "BB", B->X
      *>                                                [AXXA]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1907IC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X5   PIC X(4) VALUE "ABCA".
       01 X6   PIC X(4) VALUE "ABBA".
       01 X7   PIC X(4) VALUE "ABAB".
       01 X8   PIC X(4) VALUE "ABBA".
       PROCEDURE DIVISION.
       MAIN.
           INSPECT X5 CONVERTING X5 TO "WXYZ"
           DISPLAY "F1=[" X5 "]"
           INSPECT X6 CONVERTING "AB" TO X6(3:2)
           DISPLAY "F2=[" X6 "]"
           INSPECT X7 CONVERTING "AB" TO "BA" AFTER X7(1:1)
           DISPLAY "F3=[" X7 "]"
           INSPECT X8 CONVERTING X8(2:2) TO "XY"
           DISPLAY "F4=[" X8 "]"
           EXIT PROGRAM.
       END PROGRAM PB1907IC.
      *>--- test
      *> id: l1c15_inspect_converting_duplicate_first
      *> rules: [GR-14.9.22.4-23]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.22.4 GR23 — CONVERTING: a character repeated in
      *> the FROM operand is replaced per its FIRST occurrence.
      *> Rule: "If the same character appears more than once in the
      *> data item referenced by identifier-6 or in literal-4, the
      *> first occurrence of the character is used for replacement."
      *> cite.py: OK  §2023:14.9.22.4 GR23  (General rules)
      *> DERIVATION (both FROM arms, literal-4 and identifier-6):
      *>  L1: V1 = "abcabc" CONVERTING "aab" TO "XYZ".  'a' occurs at
      *>   FROM positions 1 and 2; the first (1) pairs with 'X'.  'b'
      *>   pairs with 'Z'; 'c' is not in FROM and is unchanged.
      *>   => "XZcXZc".  (A last-occurrence reading gives "YZcYZc".)
      *>  L2: V2 = "abcabc" CONVERTING FROMS ("bab") TO TOS ("123").
      *>   'b' first at FROM position 1 -> '1'; 'a' at position 2 ->
      *>   '2'; 'c' unchanged => "21c21c".  (Last occurrence of 'b' is
      *>   position 3 -> '3', which would give "23c23c".)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C15A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V1    PIC X(6) VALUE "abcabc".
       01 V2    PIC X(6) VALUE "abcabc".
       01 FROMS PIC X(3) VALUE "bab".
       01 TOS   PIC X(3) VALUE "123".
       PROCEDURE DIVISION.
       MAIN-P.
           INSPECT V1 CONVERTING "aab" TO "XYZ".
           DISPLAY "L1=" V1.
           INSPECT V2 CONVERTING FROMS TO TOS.
           DISPLAY "L2=" V2.
           GOBACK.
       END PROGRAM L1C15A.
      *>--- test
      *> id: pb5089-inspect-converting-repeated-character-85
      *> rules: [GR-14.9.22.4-23]
      *>---
      *> kb/Work PB5089: refused at --std 85 only.
      *> §1985:VI.6.18.3 SR10: "The same character must not appear
      *> more than once either in literal-4 or in the data item
      *> referenced by identifier-6". Literal-4 "ABA" holds A twice,
      *> so the statement breaks the rule at --std 85 (from 2002 the
      *> first occurrence decides, GR23 of 2023).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEG5089A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-X  PIC X(6) VALUE "ABCDAB".
       01  WS-F  PIC XX VALUE "AB".
       01  WS-T1 PIC X VALUE "0".
       01  WS-T2 PIC XX VALUE "00".
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT WS-X CONVERTING "ABA" TO "XYZ".
           DISPLAY WS-X.
           STOP RUN.
