      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_18_2
      *> rules: [1985-FMT-VI.6.18.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.2 (THE INSPECT STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPT1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TEXT     PIC X(9) VALUE "BANANAXAA".
       01  WS-CNT      PIC 9(2) VALUE ZERO.
       01  WS-CN2      PIC 9(2) VALUE ZERO.
       01  WS-FROM     PIC X(3) VALUE "AM*".
       01  WS-TO       PIC X(3) VALUE "EN+".
       01  WS-CNT-E PIC Z9.
       01  WS-CN2-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           INSPECT WS-TEXT TALLYING WS-CNT FOR ALL "A"
               BEFORE INITIAL "X".
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E.
           INSPECT WS-TEXT REPLACING ALL "A" BY "O"
               AFTER INITIAL "N".
           DISPLAY WS-TEXT.
           MOVE ZERO TO WS-CNT.
           INSPECT WS-TEXT TALLYING
               WS-CNT FOR CHARACTERS AFTER INITIAL "X"
               WS-CN2 FOR LEADING "B" ALL "O" BEFORE INITIAL "X".
           MOVE WS-CNT TO WS-CNT-E
           MOVE WS-CN2 TO WS-CN2-E
           DISPLAY WS-CNT-E " " WS-CN2-E.
           INSPECT WS-TEXT REPLACING
               FIRST "N" BY "M"
               LEADING "B" BY "C"
               CHARACTERS BY "*" AFTER INITIAL "X".
           DISPLAY WS-TEXT.
           MOVE ZERO TO WS-CNT.
           INSPECT WS-TEXT
               TALLYING WS-CNT FOR ALL "O"
               REPLACING ALL "O" BY "A" BEFORE INITIAL "X".
           MOVE WS-CNT TO WS-CNT-E
           DISPLAY WS-CNT-E " " WS-TEXT.
           INSPECT WS-TEXT CONVERTING WS-FROM TO WS-TO
               AFTER INITIAL "C" BEFORE INITIAL "X".
           DISPLAY WS-TEXT.
           INSPECT WS-TEXT CONVERTING "X*" TO "Y+".
           DISPLAY WS-TEXT.
           EXIT PROGRAM.
       END PROGRAM INSPT1.
      *>--- test
      *> id: 1985-GR-VI_6_18_4-1
      *> rules: [1985-GR-VI.6.18.4-1]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR1 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  N   PIC 9.
           05  T   PIC X OCCURS 1 TO 5 TIMES DEPENDING ON N.
       01  C1  PIC 99 VALUE 0.
       01  C2  PIC 99 VALUE 0.
       01  C3  PIC 99 VALUE 0.
       01  C4  PIC 99 VALUE 0.
       01  C1-E PIC Z9.
       01  C2-E PIC Z9.
       01  C3-E PIC Z9.
       01  C4-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO N.
           MOVE "A" TO T (1) T (2) T (3) T (4) T (5).
           MOVE 3 TO N.
           INSPECT G TALLYING C1 FOR CHARACTERS.
           MOVE C1 TO C1-E
           DISPLAY C1-E.
           INSPECT G TALLYING C2 FOR ALL "A".
           MOVE C2 TO C2-E
           DISPLAY C2-E.
           INSPECT G REPLACING ALL "A" BY "B".
           DISPLAY "[" G "]".
           INSPECT G TALLYING C3 FOR ALL "B".
           MOVE C3 TO C3-E
           DISPLAY C3-E.
           INSPECT G TALLYING C4 FOR CHARACTERS
               REPLACING ALL "B" BY "C".
           MOVE C4 TO C4-E
           DISPLAY C4-E.
           DISPLAY "[" G "]".
           EXIT PROGRAM.
       END PROGRAM INSPLEN.
      *>--- test
      *> id: g85_bf16_01
      *> rules: [1985-GR-VI.6.18.4-1, 1985-GR-VI.6.18.4-4, 1985-GR-VI.6.18.4-6, 1985-GR-VI.6.18.4-10, 1985-GR-VI.6.18.4-11, 1985-GR-VI.6.18.4-14, 1985-GR-VI.6.18.4-18]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR1 GR4 GR6 GR10 GR11 GR14 GR18 - INSPECT
      *> general rules over fixed inputs; each DISPLAY line is keyed
      *> to the rule it pins (G=GR1, I=GR4, P=GR6, L=GR10, C=GR11,
      *> T=GR14, V=GR18). The 1985 text is the oracle:
      *>
      *> GR1 "identifier-1 is treated as if it were a sending data
      *>   item" with §1985:VI.5.8.4 GR3b: a group holding its own
      *>   OCCURS DEPENDING object uses, as a sending item, only the
      *>   part the object specifies; as a receiving item, its
      *>   maximum length. MOVE "5AABAA" fills all six positions,
      *>   then GC=2: the inspected extent is "2AA".
      *>   G1 TALLYING FOR CHARACTERS                       -> 03
      *>      (a maximum-length extent would give 06)
      *>   G2 is format 2, where GR1 alone makes identifier-1 a
      *>      sending item (format 1 has GR9). REPLACING ALL "A"
      *>      BY "B" BEFORE INITIAL "AB": "AB" is not in "2AA", so
      *>      BEFORE acts as absent (GR8b), both A change  -> [2BB]
      *>      (the maximum "2AABAA" has "AB" at 3-4, only
      *>      position 2 would change: [2BA])
      *>   G3 refill, GC=1, TALLYING FOR ALL "A" over "1A"  -> 01
      *>      (positions beyond the count are undefined by
      *>      §1985:VI.5.8.4 GR2, so none is displayed)
      *> GR4 identifier-3..7 act as literal-1..5 with their whole
      *>   content (the trailing space is a character).
      *>   I1 "A A AA" ALL PAT ("A ", identifier-3): 1-2, 3-4  -> 02
      *>   I2 "ABABB " CHARACTERS BEFORE INITIAL DL4 ("B ",
      *>      identifier-4): first "B " at 5-6 (GR8b)         -> 04
      *>   I3 "A A AA" REPLACING ALL PAT BY REP ("* ",
      *>      identifier-5)                                 -> [* * AA]
      *>   I4 "A A AA" CONVERTING FR ("A ") TO TT ("a_")
      *>      (identifier-6, identifier-7)                  -> [a_a_aa]
      *> GR6 each properly matched occurrence is tallied or
      *>   replaced; GR7c resumes right of the match.
      *>   P1 "ABCABCAB" ALL "AB": 1, 4, 7                   -> 03
      *>   P2 same, REPLACING ALL "AB" BY "xy"         -> [xyCxyCxy]
      *>   P3 "AAAAA" ALL "AA": 1-2, 3-4; 5 alone fails      -> 02
      *> GR10 ALL and LEADING carry to each succeeding literal-1.
      *>   L1 "AAXB" FOR LEADING "A" "B": B is LEADING too and is
      *>      not at position 1 (GR12b), so only 1-2 count   -> 02
      *>      (B taken as ALL would give 03)
      *>   L2 "AAXB" FOR LEADING "A" ALL "B": ALL takes over  -> 03
      *>   L3 "BAXB" FOR ALL "A" "B": B, A, B                 -> 03
      *> GR11 identifier-2 is not initialized: C5 VALUE 5.
      *>   C1 "AAB" ALL "A" adds 2                           -> 07
      *>   C2 the same INSPECT again adds 2 more             -> 09
      *> GR14 ALL, LEADING, FIRST carry to each succeeding BY phrase.
      *>   T1 "ABAB" FIRST "A" BY "X" "B" BY "Y": B is FIRST too
      *>      (GR15d), so only its leftmost changes          -> [XYAB]
      *>   T2 "ABCABC" FIRST "A" BY "X" ALL "B" BY "Y" "C" BY "Z"
      *>                                                  -> [XYZAYZ]
      *>   T3 "AABA" LEADING "A" BY "x" "B" BY "y": B is LEADING,
      *>      not at position 1; the A at 4 is not contiguous
      *>      (GR15c)                                        -> [xxBA]
      *> GR18 CONVERTING is a format 2 with one ALL phrase per
      *>   character of literal-4, by ordinal position.
      *>   V1 "CAB" CONVERTING "ABC" TO "zyx"                -> [xzy]
      *>   V2 "AABB" CONVERTING "AB" TO "BA": one statement, each
      *>      position replaced once                        -> [BBAA]
      *>      (two successive replacements would give AAAA)
      *> Each leg fails when its rule is not applied: the
      *> alternative value each would show is named above.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1601.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  GC  PIC 9.
           05  GE  PIC X OCCURS 1 TO 5 TIMES DEPENDING ON GC.
       01  N   PIC 99.
       01  C5  PIC 99 VALUE 5.
       01  X3  PIC X(3).
       01  X4  PIC X(4).
       01  X5  PIC X(5).
       01  X6  PIC X(6).
       01  X8  PIC X(8).
       01  Q   PIC X(6).
       01  W6  PIC X(6).
       01  PAT PIC X(2) VALUE "A ".
       01  DL4 PIC X(2) VALUE "B ".
       01  REP PIC X(2) VALUE "* ".
       01  FR  PIC X(2) VALUE "A ".
       01  TT  PIC X(2) VALUE "a_".
       01  N-E PIC Z9.
       01  C5-E PIC Z9.
       PROCEDURE DIVISION.
       P0.
      * GR1
           MOVE "5AABAA" TO G.
           MOVE 2 TO GC.
           MOVE 0 TO N.
           INSPECT G TALLYING N FOR CHARACTERS.
           MOVE N TO N-E
           DISPLAY "G1=" N-E.
           INSPECT G REPLACING ALL "A" BY "B"
               BEFORE INITIAL "AB".
           DISPLAY "G2=[" G "]".
           MOVE "5AAAAA" TO G.
           MOVE 1 TO GC.
           MOVE 0 TO N.
           INSPECT G TALLYING N FOR ALL "A".
           MOVE N TO N-E
           DISPLAY "G3=" N-E.
      * GR4
           MOVE "A A AA" TO Q.
           MOVE 0 TO N.
           INSPECT Q TALLYING N FOR ALL PAT.
           MOVE N TO N-E
           DISPLAY "I1=" N-E.
           MOVE "ABABB " TO W6.
           MOVE 0 TO N.
           INSPECT W6 TALLYING N FOR CHARACTERS BEFORE INITIAL DL4.
           MOVE N TO N-E
           DISPLAY "I2=" N-E.
           INSPECT Q REPLACING ALL PAT BY REP.
           DISPLAY "I3=[" Q "]".
           MOVE "A A AA" TO Q.
           INSPECT Q CONVERTING FR TO TT.
           DISPLAY "I4=[" Q "]".
      * GR6
           MOVE "ABCABCAB" TO X8.
           MOVE 0 TO N.
           INSPECT X8 TALLYING N FOR ALL "AB".
           MOVE N TO N-E
           DISPLAY "P1=" N-E.
           INSPECT X8 REPLACING ALL "AB" BY "xy".
           DISPLAY "P2=[" X8 "]".
           MOVE "AAAAA" TO X5.
           MOVE 0 TO N.
           INSPECT X5 TALLYING N FOR ALL "AA".
           MOVE N TO N-E
           DISPLAY "P3=" N-E.
      * GR10
           MOVE "AAXB" TO X4.
           MOVE 0 TO N.
           INSPECT X4 TALLYING N FOR LEADING "A" "B".
           MOVE N TO N-E
           DISPLAY "L1=" N-E.
           MOVE 0 TO N.
           INSPECT X4 TALLYING N FOR LEADING "A" ALL "B".
           MOVE N TO N-E
           DISPLAY "L2=" N-E.
           MOVE "BAXB" TO X4.
           MOVE 0 TO N.
           INSPECT X4 TALLYING N FOR ALL "A" "B".
           MOVE N TO N-E
           DISPLAY "L3=" N-E.
      * GR11
           MOVE "AAB" TO X3.
           INSPECT X3 TALLYING C5 FOR ALL "A".
           MOVE C5 TO C5-E
           DISPLAY "C1=" C5-E.
           INSPECT X3 TALLYING C5 FOR ALL "A".
           MOVE C5 TO C5-E
           DISPLAY "C2=" C5-E.
      * GR14
           MOVE "ABAB" TO X4.
           INSPECT X4 REPLACING FIRST "A" BY "X" "B" BY "Y".
           DISPLAY "T1=[" X4 "]".
           MOVE "ABCABC" TO X6.
           INSPECT X6 REPLACING FIRST "A" BY "X"
                                ALL "B" BY "Y" "C" BY "Z".
           DISPLAY "T2=[" X6 "]".
           MOVE "AABA" TO X4.
           INSPECT X4 REPLACING LEADING "A" BY "x" "B" BY "y".
           DISPLAY "T3=[" X4 "]".
      * GR18
           MOVE "CAB" TO X3.
           INSPECT X3 CONVERTING "ABC" TO "zyx".
           DISPLAY "V1=[" X3 "]".
           MOVE "AABB" TO X4.
           INSPECT X4 CONVERTING "AB" TO "BA".
           DISPLAY "V2=[" X4 "]".
           EXIT PROGRAM.
       END PROGRAM G85BF1601.
      *>--- test
      *> id: 1985-GR-VI_6_18_4-12
      *> rules: [1985-GR-VI.6.18.4-12]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR12 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TALLY85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D5  PIC X(5).
       01  C1  PIC 99.
       01  C2  PIC 99.
       01  C1-E PIC Z9.
       01  C2-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AAXAA" TO D5.
           MOVE ZERO TO C1.
           INSPECT D5 TALLYING C1 FOR ALL "A".
           MOVE C1 TO C1-E
           DISPLAY "ALL-1 " C1-E.
           MOVE "AAAAA" TO D5.
           MOVE 10 TO C1.
           INSPECT D5 TALLYING C1 FOR ALL "AA".
           MOVE C1 TO C1-E
           DISPLAY "ALL-2 " C1-E.
           MOVE "AAXAA" TO D5.
           MOVE ZERO TO C1.
           INSPECT D5 TALLYING C1 FOR LEADING "A".
           MOVE C1 TO C1-E
           DISPLAY "LEAD-1 " C1-E.
           MOVE "XAAAA" TO D5.
           MOVE ZERO TO C1.
           INSPECT D5 TALLYING C1 FOR LEADING "A".
           MOVE C1 TO C1-E
           DISPLAY "LEAD-2 " C1-E.
           MOVE "AAXAA" TO D5.
           MOVE ZERO TO C1.
           INSPECT D5 TALLYING C1 FOR LEADING "A" AFTER INITIAL "X".
           MOVE C1 TO C1-E
           DISPLAY "LEAD-3 " C1-E.
           MOVE "AXBAA" TO D5.
           MOVE ZERO TO C1.
           INSPECT D5 TALLYING C1 FOR LEADING "A" AFTER INITIAL "X".
           MOVE C1 TO C1-E
           DISPLAY "LEAD-4 " C1-E.
           MOVE "AABBA" TO D5.
           MOVE ZERO TO C1 C2.
           INSPECT D5 TALLYING C1 FOR LEADING "A"
                               C2 FOR LEADING "B".
           MOVE C1 TO C1-E
           MOVE C2 TO C2-E
           DISPLAY "LEAD-5 " C1-E " " C2-E.
           MOVE "AAXAA" TO D5.
           MOVE ZERO TO C1.
           INSPECT D5 TALLYING C1 FOR CHARACTERS.
           MOVE C1 TO C1-E
           DISPLAY "CHAR-1 " C1-E.
           MOVE ZERO TO C1 C2.
           INSPECT D5 TALLYING C1 FOR ALL "A"
                               C2 FOR CHARACTERS.
           MOVE C1 TO C1-E
           MOVE C2 TO C2-E
           DISPLAY "CHAR-2 " C1-E " " C2-E.
           MOVE ZERO TO C1.
           INSPECT D5 TALLYING C1 FOR CHARACTERS BEFORE INITIAL "X".
           MOVE C1 TO C1-E
           DISPLAY "CHAR-3 " C1-E.
           EXIT PROGRAM.
       END PROGRAM TALLY85.
      *>--- test
      *> id: 1985-GR-VI_6_18_4-13
      *> rules: [1985-GR-VI.6.18.4-13]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR13 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP13.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1   PIC X(6) VALUE "ABBCAB".
       01  W3   PIC X    VALUE "B".
       01  W4   PIC X    VALUE "C".
       01  CNT  PIC 99   VALUE 0.
       01  CN2  PIC 99   VALUE 0.
       01  CNT-E PIC Z9.
       01  CN2-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           INSPECT W1 TALLYING CNT FOR ALL W3 BEFORE INITIAL W4.
           MOVE CNT TO CNT-E
           DISPLAY CNT-E.
           INSPECT W1 TALLYING CN2 FOR ALL W3 AFTER INITIAL W4.
           MOVE CN2 TO CN2-E
           DISPLAY CN2-E.
           DISPLAY W1 W3 W4.
           EXIT PROGRAM.
       END PROGRAM INSP13.
      *>--- test
      *> id: 1985-GR-VI_6_18_4-15
      *> rules: [1985-GR-VI.6.18.4-15]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR15 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP15.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X(4) VALUE "ABCD".
       01  W2 PIC X(4) VALUE "ABAB".
       01  W3 PIC X(4) VALUE "AABA".
       01  W4 PIC X(4) VALUE "BAAB".
       01  W5 PIC X(4) VALUE "BABA".
       01  W6 PIC X(4) VALUE "BAAB".
       01  W7 PIC X(4) VALUE "BABA".
       PROCEDURE DIVISION.
       P1.
           INSPECT W1 REPLACING CHARACTERS BY "Z".
           DISPLAY W1.
           INSPECT W2 REPLACING ALL "A" BY "X".
           DISPLAY W2.
           INSPECT W3 REPLACING LEADING "A" BY "X".
           DISPLAY W3.
           INSPECT W4 REPLACING LEADING "A" BY "X".
           DISPLAY W4.
           INSPECT W5 REPLACING FIRST "A" BY "X".
           DISPLAY W5.
           INSPECT W6 REPLACING LEADING "A" BY "X" AFTER INITIAL "B".
           DISPLAY W6.
           INSPECT W7 REPLACING FIRST "A" BY "X" FIRST "A" BY "Y".
           DISPLAY W7.
           EXIT PROGRAM.
       END PROGRAM INSP15.
      *>--- test
      *> id: 1985-GR-VI_6_18_4-17
      *> rules: [1985-GR-VI.6.18.4-17]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR17 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witnesses-85m drafting pass (a
      *> first draft for a 1985 rule no pass had drafted, its
      *> expectation derived from the rule's text and its citations
      *> checked with cite.py) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPF3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  T-TAB.
           05  T PIC X(4) OCCURS 5 TIMES.
       01  SUB1 PIC 9 VALUE 1.
       01  W PIC X(5) VALUE "AAXAA".
       01  CNT PIC 99 VALUE 0.
       01  SUB1-E PIC Z9.
       01  CNT-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AAXA" TO T (1).
           MOVE "AXXX" TO T (2).
           MOVE "XAXX" TO T (3).
           MOVE "XXXX" TO T (4).
           MOVE "XXXX" TO T (5).
           INSPECT T (SUB1) TALLYING SUB1 FOR ALL "A"
               REPLACING ALL "A" BY "B".
           MOVE SUB1 TO SUB1-E
           DISPLAY "SUB1 " SUB1-E.
           DISPLAY T (1) " " T (2) " " T (3) " " T (4).
           INSPECT W TALLYING CNT FOR CHARACTERS BEFORE "X"
               REPLACING ALL "A" BY "Z" AFTER "X".
           MOVE CNT TO CNT-E
           DISPLAY CNT-E " " W.
           EXIT PROGRAM.
       END PROGRAM INSPF3.
      *>--- test
      *> id: 1985-GR-VI_6_18_4-2
      *> rules: [1985-GR-VI.6.18.4-2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR2 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPLR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  DX  PIC X(5).
       01  DA  PIC A(5).
       01  DN  PIC 9(5).
       01  C1  PIC 99.
       01  C1-E PIC Z9.
       01  DN-E PIC ZZZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "AAAAA" TO DX.
           INSPECT DX REPLACING ALL "AA" BY "XY".
           DISPLAY "PAIRS " DX.
           MOVE "ABABA" TO DX.
           INSPECT DX REPLACING FIRST "A" BY "Z".
           DISPLAY "FIRST " DX.
           MOVE "BBABB" TO DX.
           INSPECT DX REPLACING LEADING "B" BY "Z".
           DISPLAY "LEADING " DX.
           MOVE "AXAXA" TO DX.
           MOVE ZERO TO C1.
           INSPECT DX TALLYING C1 FOR ALL "A" BEFORE INITIAL "X".
           MOVE C1 TO C1-E
           DISPLAY "BEFORE " C1-E.
           MOVE ZERO TO C1.
           INSPECT DX TALLYING C1 FOR ALL "A" AFTER INITIAL "X".
           MOVE C1 TO C1-E
           DISPLAY "AFTER " C1-E.
           MOVE "QQQRQ" TO DA.
           INSPECT DA REPLACING ALL "QQ" BY "ST" FIRST "Q" BY "U".
           DISPLAY "ALPHABETIC " DA.
           MOVE 11101 TO DN.
           INSPECT DN REPLACING ALL "11" BY "23" FIRST "1" BY "9".
           MOVE DN TO DN-E
           DISPLAY "NUMERIC " DN-E.
           MOVE 00120 TO DN.
           MOVE ZERO TO C1.
           INSPECT DN TALLYING C1 FOR LEADING "0".
           MOVE C1 TO C1-E
           DISPLAY "ZEROS " C1-E.
           EXIT PROGRAM.
       END PROGRAM INSPLR.
      *>--- test
      *> id: pb5375-inspect-scaled-numeric-characters
      *> rules: [1985-GR-VI.6.18.4-3, 1985-GR-VI.5.9.4-8]
      *> accept: [85]
      *>---
      *> kb/Work PB5375. §1985:VI.6.18.4 GR3b: an unsigned numeric data
      *> item "is inspected as though it had been redefined as
      *> alphanumeric", and §1985:VI.5.9.4 GR8 says of the PICTURE symbol
      *> P that "the scaling position character 'P' is not counted in the
      *> size of the data item", so the item holds only the characters
      *> its 9s describe. A9 is PIC 9PP holding 500: one character, "5",
      *> so it holds no zero, TALLYING FOR CHARACTERS counts 1 and
      *> REPLACING ALL "5" BY "7" leaves the group of A9 and the four
      *> characters after it five characters long. V9 is PIC VPP9 holding
      *> .007: the one character "7". A signed item (S9 is S9PP holding
      *> -500) is inspected as an unsigned numeric item of the same
      *> length (GR3c), so its CHARACTERS also count 1. The group G holds
      *> A9 and "ABCD", and is five characters long before and after.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5375A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  A9 PIC 9PP VALUE 500.
           05  AX PIC X(4) VALUE "ABCD".
       01  V9 PIC VPP9 VALUE .007.
       01  S9 PIC S9PP VALUE -500.
       01  T1 PIC 99 VALUE 0.
       01  T2 PIC 99 VALUE 0.
       01  T3 PIC 99 VALUE 0.
       01  T4 PIC 99 VALUE 0.
       01  T5 PIC 99 VALUE 0.
       01  TZ PIC 99 VALUE 0.
       01  T1-E PIC Z9.
       01  T2-E PIC Z9.
       01  T3-E PIC Z9.
       01  T4-E PIC Z9.
       01  T5-E PIC Z9.
       01  TZ-E PIC Z9.
       01  V9-E PIC .999.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT A9 TALLYING T1 FOR ALL "0".
           INSPECT A9 TALLYING T2 FOR CHARACTERS.
           INSPECT V9 TALLYING T3 FOR ALL "0".
           INSPECT V9 TALLYING T4 FOR CHARACTERS.
           INSPECT S9 TALLYING T5 FOR CHARACTERS.
           INSPECT AX TALLYING TZ FOR ALL "5".
           MOVE T1 TO T1-E
           MOVE T2 TO T2-E
           MOVE T3 TO T3-E
           MOVE T4 TO T4-E
           MOVE T5 TO T5-E
           MOVE TZ TO TZ-E
           DISPLAY "TALLY " T1-E " " T2-E " " T3-E " " T4-E " " T5-E " "
               TZ-E.
           DISPLAY "BEFORE [" G "]".
           INSPECT G TALLYING TZ FOR ALL "0".
           INSPECT A9 REPLACING ALL "5" BY "7".
           MOVE TZ TO TZ-E
           DISPLAY "AFTER [" G "] " TZ-E.
           INSPECT V9 REPLACING ALL "7" BY "8".
           MOVE V9 TO V9-E
           DISPLAY "V9 " V9-E.
           EXIT PROGRAM.
       END PROGRAM PB5375A.
      *>--- test
      *> id: 1985-GR-VI_6_18_4-5
      *> rules: [1985-GR-VI.6.18.4-5]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR5 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witness-drafting pass (a rule the
      *> audit never drafted) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPONCE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  D4  PIC X(4).
       01  I   PIC 9.
       01  CNT-TABLE.
           05  CNT  PIC 9 OCCURS 3 TIMES.
       01  ROW-TABLE.
           05  ROW  PIC X(3) OCCURS 3 TIMES.
       01  LIT-TABLE.
           05  LIT  PIC X OCCURS 3 TIMES.
       01  C1  PIC 99.
       01  I-E PIC X.
       01  CNT-E1 PIC X.
       01  CNT-E2 PIC X.
       01  CNT-E3 PIC X.
       01  C1-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "BABA" TO D4.
           MOVE ZERO TO CNT (1) CNT (2) CNT (3).
           MOVE 1 TO I.
           INSPECT D4 TALLYING I FOR ALL "B"
                               CNT (I) FOR ALL "A".
           MOVE I TO I-E
           MOVE CNT (1) TO CNT-E1
           MOVE CNT (2) TO CNT-E2
           MOVE CNT (3) TO CNT-E3
           DISPLAY "COUNTER " I-E " " CNT-E1 CNT-E2 CNT-E3.
           MOVE "AABBBBAAA" TO ROW-TABLE.
           MOVE 1 TO I.
           INSPECT ROW (I) TALLYING I FOR ALL "A".
           MOVE I TO I-E
           DISPLAY "SUBJECT " I-E.
           MOVE "XAXA" TO D4.
           MOVE "ABB" TO LIT-TABLE.
           MOVE 1 TO I.
           MOVE ZERO TO C1.
           INSPECT D4 TALLYING I FOR ALL "X"
                               C1 FOR ALL LIT (I).
           MOVE I TO I-E
           MOVE C1 TO C1-E
           DISPLAY "OPERAND " I-E " " C1-E.
           MOVE "abb" TO LIT-TABLE.
           MOVE 1 TO I.
           MOVE ZERO TO C1.
           INSPECT D4 TALLYING I FOR ALL "X"
               C1 FOR ALL FUNCTION UPPER-CASE (LIT (I)).
           MOVE I TO I-E
           MOVE C1 TO C1-E
           DISPLAY "FUNCTION " I-E " " C1-E.
           EXIT PROGRAM.
       END PROGRAM INSPONCE.
      *>--- test
      *> id: 1985-GR-VI_6_18_4-7
      *> rules: [1985-GR-VI.6.18.4-7]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR7 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from the confirmation pass's redraft (WEAK original) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPGR7.
       ENVIRONMENT DIVISION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1   PIC X(5) VALUE "ABABA".
       01  W2   PIC X(4) VALUE "AAAA".
       01  W3   PIC X(5) VALUE "AABAA".
       01  W4   PIC X(5) VALUE "ABABA".
       01  W5   PIC X(5) VALUE "ABABA".
       01  W6   PIC X(5) VALUE "ABABA".
       01  C1   PIC 99 VALUE 0.
       01  C2   PIC 99 VALUE 0.
       01  C3   PIC 99 VALUE 0.
       01  C4   PIC 99 VALUE 0.
       01  C5   PIC 99 VALUE 0.
       01  C6   PIC 99 VALUE 0.
       01  C7   PIC 99 VALUE 0.
       01  C8   PIC 99 VALUE 0.
       01  C9   PIC 99 VALUE 0.
       01  C10  PIC 99 VALUE 0.
       01  C11  PIC 99 VALUE 0.
       01  C12  PIC 99 VALUE 0.
       01  C1-E PIC Z9.
       01  C2-E PIC Z9.
       01  C3-E PIC Z9.
       01  C4-E PIC Z9.
       01  C5-E PIC Z9.
       01  C6-E PIC Z9.
       01  C7-E PIC Z9.
       01  C8-E PIC Z9.
       01  C9-E PIC Z9.
       01  C10-E PIC Z9.
       01  C11-E PIC Z9.
       01  C12-E PIC Z9.
       PROCEDURE DIVISION.
       P1.
           INSPECT W1 TALLYING C1 FOR ALL "AB" C2 FOR ALL "A".
           MOVE C1 TO C1-E
           MOVE C2 TO C2-E
           DISPLAY C1-E " " C2-E.
           INSPECT W1 TALLYING C3 FOR ALL "A" C4 FOR ALL "AB".
           MOVE C3 TO C3-E
           MOVE C4 TO C4-E
           DISPLAY C3-E " " C4-E.
           INSPECT W2 TALLYING C5 FOR ALL "AAA".
           MOVE C5 TO C5-E
           DISPLAY C5-E.
           INSPECT W3 TALLYING C6 FOR ALL "AB".
           MOVE C6 TO C6-E
           DISPLAY C6-E.
           INSPECT W1 TALLYING C7 FOR ALL "B" C8 FOR CHARACTERS.
           MOVE C7 TO C7-E
           MOVE C8 TO C8-E
           DISPLAY C7-E " " C8-E.
           INSPECT W1 TALLYING C9 FOR CHARACTERS C10 FOR ALL "B".
           MOVE C9 TO C9-E
           MOVE C10 TO C10-E
           DISPLAY C9-E " " C10-E.
           INSPECT W3 TALLYING C11 FOR LEADING "A" C12 FOR ALL "A".
           MOVE C11 TO C11-E
           MOVE C12 TO C12-E
           DISPLAY C11-E " " C12-E.
           INSPECT W4 REPLACING ALL "AB" BY "XY" ALL "A" BY "Z".
           DISPLAY W4.
           INSPECT W5 REPLACING ALL "A" BY "B" ALL "B" BY "A".
           DISPLAY W5.
           INSPECT W6 REPLACING FIRST "B" BY "X" ALL "B" BY "Y".
           DISPLAY W6.
           EXIT PROGRAM.
       END PROGRAM INSPGR7.
      *>--- test
      *> id: 1985-GR-VI_6_18_4-8
      *> rules: [1985-GR-VI.6.18.4-8]
      *> accept: [85]
      *>---
      *> §1985:VI.6.18.4 GR8 (THE INSPECT STATEMENT). An output test:
      *> the program must translate and run at 85 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the witnesses-85m drafting pass (a
      *> first draft for a 1985 rule no pass had drafted, its
      *> expectation derived from the rule's text and its citations
      *> checked with cite.py) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSPBA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W  PIC X(9).
       01  W2 PIC X(7) VALUE "XAYAXAY".
       01  W3 PIC X(5).
       01  C1 PIC 99.
       01  C1-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCABCABC" TO W.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A".
           MOVE C1 TO C1-E
           DISPLAY "T1 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A" BEFORE "C".
           MOVE C1 TO C1-E
           DISPLAY "T2 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A" AFTER "C".
           MOVE C1 TO C1-E
           DISPLAY "T3 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A" BEFORE "Z".
           MOVE C1 TO C1-E
           DISPLAY "T4 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A" AFTER "Z".
           MOVE C1 TO C1-E
           DISPLAY "T5 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR CHARACTERS BEFORE "B".
           MOVE C1 TO C1-E
           DISPLAY "T6 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR CHARACTERS AFTER "B".
           MOVE C1 TO C1-E
           DISPLAY "T7 " C1-E.
           MOVE 0 TO C1.
           INSPECT W2 TALLYING C1 FOR ALL "A" AFTER "X" BEFORE "Y".
           MOVE C1 TO C1-E
           DISPLAY "T8 " C1-E.
           MOVE 0 TO C1.
           INSPECT W TALLYING C1 FOR ALL "A" BEFORE "CA".
           MOVE C1 TO C1-E
           DISPLAY "T9 " C1-E.
           INSPECT W REPLACING ALL "A" BY "Z" AFTER "C".
           DISPLAY "R1 " W.
           MOVE "ABCABCABC" TO W.
           INSPECT W REPLACING CHARACTERS BY "*" BEFORE "C".
           DISPLAY "R2 " W.
           MOVE "AACAC" TO W3.
           INSPECT W3 REPLACING ALL "A" BY "C" BEFORE "C".
           DISPLAY "R3 " W3.
           MOVE "ABABA" TO W3.
           INSPECT W3 REPLACING ALL "A" BY "Q" AFTER "Z".
           DISPLAY "R4 " W3.
           EXIT PROGRAM.
       END PROGRAM INSPBA.
