*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb559-value-connective-crossed
*> rules: [FMT-13.18.63.2]
*> portable: unverified
*>---
*> kb/Work PB559 - ISO 1989:2023 13.18.63.2. Formats 2 (table), 3 (condition-name) and 4 (report-section)
*> each print their leading words as a TWO-LINE REQUIRED CHOICE, "VALUE IS" over "VALUES ARE", and 5.2.6.3
*> makes a brace choice exactly one of its alternatives - so VALUE pairs with IS and VALUES pairs with ARE.
*> "VALUES IS" is the cross-product of that choice and is printed by no format of the clause.
*> 13.18.63.3 SR39 states the identical pairing in WORDS for Format 5, the one format that detaches the
*> connective: "If the word VALUE is specified, the word IS may be specified. If the word VALUES is
*> specified, the word ARE may be specified." That is the standard confirming, where it had to be said
*> outside a figure, exactly what the other formats say with a brace.
*> The subject here is a level-88 entry, so the format is 3 (13.18.63.3 SR33), which reaches SR17's
*> VALUE/VALUES equivalence through SR24 - VALUES itself is legal here, and only its pairing with IS is not.
*> The legal spellings are pinned POSITIVELY by 2002/l1_value_values_equivalent_2002 and
*> 2023/l1_value_values_equivalent, which write all four printed heads and assert they agree.
*> MEASURED before the fix: rc 0 at every edition. EDITION-INVARIANT: the figures' brace is unchanged
*> across 1985/2002/2014/2023 and Annex E records no change; MEASURED rejected at all four.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB559A.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 CV PIC 9 VALUE 1.
   88 CN VALUES IS 1.
PROCEDURE DIVISION.
    IF CN DISPLAY "IN" END-IF.
    STOP RUN.
*>--- test
*> id: pb559-value-format1-values
*> rules: [FMT-13.18.63.2]
*> portable: unverified
*>---
*> kb/Work PB559, the other half - ISO 1989:2023 13.18.63.2 Format 1 (data-item), printed in full as:
*>     VALUE IS literal-1
*> VALUE is underlined, IS is not, and NEITHER "VALUES" NOR "ARE" appears anywhere in the figure. What
*> admits VALUES at all is 13.18.63.3 SR17, "The words VALUE and VALUES are equivalent" - and SR17 is
*> printed in the FORMAT 2 block. Format 3 reaches it through SR24 ("Syntax rules 10 and 17 above apply")
*> and Format 4 through SR34 ("Syntax rules 11, 17, and 25 above apply"). FORMAT 1 APPLIES NEITHER, so on a
*> plain data item VALUES is a spelling no general format of the clause prints.
*> This entry is Format 1 and not 2, 3 or 4 by elimination: Format 2 requires the FROM phrase (13.18.63.2),
*> Format 3 requires level-number 88 (SR33), Format 4 is the report section (SR30 excludes 3 and 5 there,
*> and this is the working-storage section). That is why the screen takes the format from its CALLER rather
*> than re-deriving it from the token sequence, which is identical to Format 3's.
*> The LEGAL Format-2 and Format-3 spellings of VALUES are pinned positively by
*> 2002/l1_value_values_equivalent_2002 and 2023/l1_value_values_equivalent, so this negative cannot be
*> satisfied by refusing VALUES everywhere.
*> EDITION-INVARIANT: Format 1 has printed one word since 1985 and Annex E records no change; MEASURED
*> rejected at all four.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB559B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 WS-X PIC 9 VALUES 1.
PROCEDURE DIVISION.
    DISPLAY WS-X.
    STOP RUN.
*>--- test
*> id: pb983_range_alphabet_in_optional
*> rules: [FMT-13.18.63.2, FMT-14.9.13.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 14.9.13.2 (the EVALUATE range-expression) and 13.18.63.2 formats 3 and 5 (the condition-name
      *> VALUE clause) all end a THROUGH range with `[ IN alphabet-name-1 ]`, and in NONE of the three printed
      *> figures is IN underlined (PDF p649 / folio 619 and p546 / folio 516). 5.2.3: optional words "are
      *> shown in uppercase and not underlined in general formats. They may be written to add clarity". So
      *> `WHEN "P" THRU "D" AL` and `88 X VALUE "P" THRU "D" AL` are the IN phrase, with the
      *> meaning 14.7.8 GR2 gives it: "When the IN alphabet-name phrase is specified, the collating
      *> sequence used for range evaluation is the collating sequence defined by that alphabet". kb/Work
      *> PB983: the EVALUATE spelling died COBOL2072 and the VALUE spelling COBOL1639.
      *>
      *> NO PROGRAM COLLATING SEQUENCE IS DECLARED, so every leg below is the OPPOSITE of what the native
      *> order answers: a phrase that is parsed but dropped flips a line.
      *>
      *> POSITIONS. `ALPHABET AL IS "Z" THRU "A"` - 12.3.7.4 GR7: the THROUGH set is assigned
      *> "successive ascending position[s]" from literal-1 to literal-2, in either direction, so Z=1 ... A=26:
      *> Q=10, P=11, O=12, M=14, D=23. WS-A holds "M" (position 14 under AL).
      *>
      *>   E1 `WHEN "P" THRU "D" AL`           11 <= 14 <= 23                     -> E1=T (native: "P">"D", empty)
      *>   E2 `WHEN WS-LO THRU WS-HI AL`       the same bounds as identifiers     -> E2=T
      *>   E3 `WHEN "P" THROUGH "D" AL ALSO "Q" THRU "M" AL` - both ranges hold 14 (10..14 includes its end
      *>      value, 14.7.8 GR2 "up to and including")                        -> E3=T (native: both empty)
      *>   E4 `WHEN "D" THRU "P"`, no phrase - the implementor arm (the native sequence here); the CONTROL
      *>                                                                          -> E4=T
      *>   V1 `88 VALUE "P" THRU "D" AL`                                          -> V1=T
      *>   V2 `88 VALUES "Q" THRU "O", "P" THRU "D" AL` - the bracket stands outside the repeated literal
      *>      group, so ONE alphabet orders both ranges: 10..12 misses 14, 11..23 holds it -> V2=T
      *>   V3 `88 VALUE "P" THRU "D" AL WHEN SET TO FALSE IS "Q"` - the printed order: the IN phrase, then the
      *>      FALSE line                                                          -> V3=T
      *>   V4 `88 VALUE "P" THRU K-D IN AL`, K-D a constant-name for "D" (13.10.3 SR2 - a constant-name "may
      *>      be used anywhere that a format specifies a literal"): IN after a WORD, which only the symbol
      *>      tells from a qualifier (8.3.2.2 - one word, one type)               -> V4=T
      *>   V5 `88 VALUE "P" THRU K-D AL` - the same with IN omitted              -> V5=T
      *> Then 13.18.63.4 GR20: "the value of literal-4 from the FALSE phrase is placed in the associated
      *> conditional-variable" by `SET V3 TO FALSE`                              -> WS-A=Q
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB983RNGINOPT.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "Z" THRU "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K-D CONSTANT AS "D".
       01 WS-LO PIC X VALUE "P".
       01 WS-HI PIC X VALUE "D".
       01 WS-A PIC X VALUE "M".
           88 V1 VALUE "P" THRU "D" AL.
           88 V2 VALUES "Q" THRU "O", "P" THRU "D" AL.
           88 V3 VALUE "P" THRU "D" AL WHEN SET TO FALSE IS "Q".
           88 V4 VALUE "P" THRU K-D IN AL.
           88 V5 VALUE "P" THRU K-D AL.
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-A
               WHEN "P" THRU "D" AL DISPLAY "E1=T"
               WHEN OTHER           DISPLAY "E1=F"
           END-EVALUATE
           EVALUATE WS-A
               WHEN WS-LO THRU WS-HI AL DISPLAY "E2=T"
               WHEN OTHER               DISPLAY "E2=F"
           END-EVALUATE
           EVALUATE WS-A ALSO WS-A
               WHEN "P" THROUGH "D" AL ALSO "Q" THRU "M" AL
                   DISPLAY "E3=T"
               WHEN OTHER
                   DISPLAY "E3=F"
           END-EVALUATE
           EVALUATE WS-A
               WHEN "D" THRU "P" DISPLAY "E4=T"
               WHEN OTHER        DISPLAY "E4=F"
           END-EVALUATE
           IF V1 DISPLAY "V1=T" ELSE DISPLAY "V1=F" END-IF
           IF V2 DISPLAY "V2=T" ELSE DISPLAY "V2=F" END-IF
           IF V3 DISPLAY "V3=T" ELSE DISPLAY "V3=F" END-IF
           IF V4 DISPLAY "V4=T" ELSE DISPLAY "V4=F" END-IF
           IF V5 DISPLAY "V5=T" ELSE DISPLAY "V5=F" END-IF
           SET V3 TO FALSE
           DISPLAY "WS-A=" WS-A
           GOBACK.
END PROGRAM PB983RNGINOPT.
*>--- test
*> id: pb576_file_section_value_initialize
*> rules: [GR-13.18.63.4-1, GR-13.18.63.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB576 — ISO 13.18.63.4 GR2, "In the file section, VALUE clauses take effect only during the
      *> execution of an INITIALIZE statement. The initial value of the data items in the file section is
      *> undefined." No spec-derived test pinned the operative half, and for a record item whose usage is
      *> float-short / float-long / float-extended the ONE path the rule names could not execute at all until
      *> kb/Work PB420 (commit 2a9832f4b) removed the INITIALIZE emitter's float-receiver loud - so GR2's whole
      *> float population was undelivered. Every expected value below is derived from the rules, not measured:
      *>   L1 the operative half over all three categories, including the float member the refutation named.
      *>      R1/R2 take their literals; R3 is compared against a MOVE of the SAME literal into the SAME usage,
      *>      because GR1 gives it "an approximation of the arithmetic value of the literal" and 14.9.25 gives the
      *>      MOVE the same approximation - so SAME is the rule's own assertion and no float rendering is pinned.
      *>   L2 the boundary: a PLAIN INITIALIZE does not apply the VALUE clause at all. 14.9.20.4 GR5c4 qualifies
      *>      every elementary item ("Neither the REPLACING phrase nor the VALUE phrase is specified") and GR6c's
      *>      fill table supplies the CATEGORY DEFAULT - alphanumeric SPACES, numeric ZEROES, and ZEROES for the
      *>      float member, which is category numeric by 8.5.2. The VALUE clause is not what is applied here, and
      *>      NE for R3 against WS-C is what proves it.
      *> ⛔ GR2's SECOND sentence is why nothing here asserts the record area's content BEFORE the INITIALIZE:
      *> "The initial value of the data items in the file section is undefined", so no conforming program can
      *> depend on it and no golden may pin it.
      *> FLOAT-LONG is COBOL-2002 (13.18.60.2); the edition floor for the TO VALUE vehicle is already witnessed by
      *> conformance:cases/14.9.20-INITIALIZE/pb420-initialize-float-to-value-85.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB576FSV.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT OUTF ASSIGN TO "pb576_fsv.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD OUTF.
       01 R.
          05 R1 PIC X(3) VALUE "ABC".
          05 R2 PIC 9(3) VALUE 123.
          05 R3 FLOAT-LONG VALUE 0.1.
       WORKING-STORAGE SECTION.
       01 WS-C FLOAT-LONG.
       PROCEDURE DIVISION.
           MOVE 0.1 TO WS-C
           OPEN OUTPUT OUTF
           MOVE "XYZ" TO R1
           MOVE 999 TO R2
           MOVE 9.0 TO R3
           INITIALIZE R ALL TO VALUE
           IF R3 = WS-C
               DISPLAY "L1 TOVAL R1=[" R1 "] R2=[" R2 "] R3=SAME"
           ELSE
               DISPLAY "L1 TOVAL R1=[" R1 "] R2=[" R2 "] R3=NE"
           END-IF
           INITIALIZE R
           IF R3 = WS-C
               DISPLAY "L2 PLAIN R1=[" R1 "] R2=[" R2 "] R3=SAME"
           ELSE
               DISPLAY "L2 PLAIN R1=[" R1 "] R2=[" R2 "] R3=NE"
           END-IF
           CLOSE OUTF
           GOBACK.
END PROGRAM PB576FSV.
*>--- test
*> id: pb208_table_value_image_seed
*> rules: [GR-13.18.63.4-12, GR-13.18.63.4-13, GR-13.18.63.4-14, GR-13.18.63.4-15]
*> accept: [2023]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB208TVI.
      *> kb/Work PB208 half 2 - A FORMAT 2 (TABLE) VALUE ON THE CHARACTER-IMAGE STORAGE LANE.
      *> GroupImageCodec.ImageInitOf is THE seeder for every image-stored backing since the PB164
      *> consolidation - Tier-B REDEFINES backings, EXTERNAL run-unit cells, BASED/ADDRESS-OF cells, the OO
      *> backings - and it read only item.RawValue, which is NULL for a table VALUE (the two carriers are
      *> mutually exclusive on DataItem).  Its `Occurs is n and > 1 ? StrRepeat(one, n)` then seeded every
      *> occurrence with the same VALUE-LESS default, so the table VALUE was DISCARDED, silently, for any leaf
      *> the aliasing put on that lane.  MEASURED on 7ed14832: the GD group below came back
      *> `3C 3C 00 00 00 00 3E 3E` - the seed simply absent.  Each 01 here is aliased by a level-01 REDEFINES
      *> (13.18.63.3 SR12 bars a VALUE in the redefinING entry, never in the redefined one, so every program
      *> here is conforming), which is what puts its members on the image lane.
      *>
      *> EXPECTED VALUES ARE DERIVED FROM THE SPEC, and were written down before the confirming run:
      *>   13.18.63.4 GR12 - "A format 2 VALUE clause initializes a table element to the value of literal-1.
      *>     The table element initialized is identified by subscript-1.  Consecutive table elements are
      *>     initialized, in turn, to the value of successive occurrences of the literal-1."
      *>   13.18.63.4 GR13 - under TO, "all occurrences of literal-1 are reused, in the order specified"
      *>     until the element identified by subscript-2 is initialized (cyclic reuse).
      *>   13.18.63.4 GR14 - with no TO phrase it is as if TO named the maximum number of occurrences.
      *>   13.18.63.4 GR15 - "If multiple specifications of the FROM phrase reference the same table element,
      *>     the value defined by the last specified FROM phrase in the VALUE clause is assigned".
      *>   13.18.63.4 GR11 carries GR5 and GR7 into format 2, so each occurrence is aligned in its own
      *>     element and the group area is the members' positions in order.
      *>   15.70.1 - ORD "returns ... the ordinal position of argument-1 in the program collating sequence.
      *>     The lowest ordinal position is 1", so ORD is the byte value PLUS ONE.
      *>   CONFORMANCE.md DOC-A.1-205 (13.18.60.4 GR4) - a BINARY item is a two's-complement integer of its
      *>     unscaled value, most significant byte first, 2 bytes for a 3-4 digit picture, and that is "the
      *>     width the item occupies in a group image".  So PIC 9(4) COMP holding 12 is the bytes 00 0C.
      *>
      *> DERIVED, PER GROUP:
      *>   GD  D2(1) = D2(2) = 12 (GR12 seeds occurrence 1, GR13 reuses the single literal for occurrence 2).
      *>       VD = "<<" + 00 0C + 00 0C + ">>";  ORD of bytes 3..6 = 1 13 1 13.  VD(7:2) is ">>" - the
      *>       FOLLOWING member's offset, pinned so a displacement can never come back unnoticed.
      *>   GA  four occurrences, two literals, TO (4): ab cd ab cd  =>  "<<abcdabcd>>"   (GR12 + GR13)
      *>   GB  three occurrences, one literal, NO TO: xy xy xy      =>  "<<xyxyxy>>"     (GR14)
      *>   GC  "A" over 1..4 then "Z" over 2..3: A Z Z A            =>  "<<AZZA>>"       (GR15)
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> GR12 + GR13 on a BYTE-FORM element, byte level, plus the following member's offset.
       01 GD.
          05 D1 PIC X(2) VALUE "<<".
          05 D2 PIC 9(4) COMP OCCURS 2 VALUE 12 FROM (1) TO (2).
          05 D3 PIC X(2) VALUE ">>".
       01 VD REDEFINES GD PIC X(8).
      *> GR13 - cyclic reuse of a two-literal list across four occurrences.
       01 GA.
          05 A1 PIC X(2) VALUE "<<".
          05 A2 PIC X(2) OCCURS 4 VALUES ARE "ab" "cd" FROM (1) TO (4).
          05 A3 PIC X(2) VALUE ">>".
       01 VA REDEFINES GA PIC X(12).
      *> GR14 - no TO phrase, so the fill runs to the maximum number of occurrences.
       01 GB.
          05 B1 PIC X(2) VALUE "<<".
          05 B2 PIC X(2) OCCURS 3 VALUE "xy" FROM (1).
          05 B3 PIC X(2) VALUE ">>".
       01 VB REDEFINES GB PIC X(10).
      *> GR15 - a later FROM phrase wins on the elements the two ranges share.
       01 GC.
          05 C1 PIC X(2) VALUE "<<".
          05 C2 PIC X OCCURS 4 VALUES ARE "A" FROM (1) TO (4) "Z" FROM (2) TO (3).
          05 C3 PIC X(2) VALUE ">>".
       01 VC REDEFINES GC PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "D=[" D2(1) "][" D2(2) "]"
           DISPLAY "DB=[" FUNCTION ORD(VD(3:1)) "][" FUNCTION ORD(VD(4:1))
                   "][" FUNCTION ORD(VD(5:1)) "][" FUNCTION ORD(VD(6:1)) "]"
           DISPLAY "DE=[" VD(1:2) "][" VD(7:2) "]"
           DISPLAY "A=[" VA "]"
           DISPLAY "B=[" VB "]"
           DISPLAY "C=[" VC "]"
           GOBACK.
END PROGRAM PB208TVI.
*>--- test
*> id: pb1722_table_value_runs
*> rules: [GR-13.18.63.4-12, GR-13.18.63.4-13, GR-13.18.63.4-15]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB1722: A TABLE'S INITIAL STATE IS EMITTED FROM ITS
      *> OCCURRENCE RUNS, NEVER ELEMENT BY ELEMENT. Expected values come
      *> from ISO/IEC 1989:2023 13.18.63.4 GR12 (odometer order), GR13
      *> ("all occurrences of literal-1 are reused, in the order
      *> specified"), GR14 (no TO = to the maximum), GR15 (the last FROM
      *> phrase wins), GR5 (a group VALUE initializes the area) and
      *> 14.9.20.4 GR5 c) 1. c (INITIALIZE ... TO VALUE restores the keyed
      *> occurrences only).
      *> R1 is 1000 x 1000: "A" "B" "C" cycle from (1 2) through (999 999)
      *> and "Z" overrides row 500, so T1 (2 1) is run position 999 = A,
      *> T1 (501 1) is 499999 = B, T1 (999 999) is 998997 = A, and
      *> T1 (1 1) / T1 (1000 1000) are outside every phrase.
      *> R2 seeds a REDEFINES-aliased image: X Y cycle over ranks 1..10.
      *> R3 is an ALL "AB" group fill over a nested table (15 positions).
      *> R4 cycles 1 2 3 4 over 20 x 30 x 7: rank 6 = 3, 7 = 4, 4199 = 4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1722TVR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 R1.
         03 G1 OCCURS 1000.
           05 T1 PIC X OCCURS 1000
              VALUE "A" "B" "C" FROM (1 2) TO (999 999)
                    "Z" FROM (500 1) TO (500 1000).
       01 R2.
         03 G2 OCCURS 4.
           05 T2 PIC X OCCURS 3 VALUE "X" "Y" FROM (1 2) TO (4 2).
       01 R2V REDEFINES R2 PIC X(12).
       01 R3 VALUE ALL "AB".
         03 G3 OCCURS 5.
           05 T3 PIC X OCCURS 3.
       01 R4.
         03 G4 OCCURS 20.
           05 H4 OCCURS 30.
             07 T4 PIC 99 OCCURS 7 VALUE 1 2 3 4 FROM (1 1 1).
       PROCEDURE DIVISION.
           DISPLAY "[" T1 (1 1) T1 (1 2) T1 (1 3) T1 (1 4) T1 (2 1)
                   T1 (500 1) T1 (500 1000) T1 (501 1) T1 (999 999)
                   T1 (1000 1000) "]".
           DISPLAY "[" R2V "]".
           DISPLAY "[" G3 (2) T3 (5 3) "]".
           DISPLAY T4 (1 1 1) T4 (1 1 7) T4 (1 2 1) T4 (20 30 7).
           MOVE ALL "*" TO R1.
           INITIALIZE R1 ALL TO VALUE.
           DISPLAY "[" T1 (1 1) T1 (1 2) T1 (1 3) T1 (1 4) T1 (2 1)
                   T1 (500 1) T1 (500 1000) T1 (501 1) T1 (999 999)
                   T1 (1000 1000) "]".
           INITIALIZE R1.
           DISPLAY "[" T1 (1 2) "]".
           GOBACK.
END PROGRAM PB1722TVR.
*>--- test
*> id: pb560_condition_value_float_and_false_2002
*> rules: [GR-13.18.63.4-17, GR-14.9.39.4-7]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB560 - the COBOL-2002 legs of the ONE level-88 VALUE recipe (ISO 14.9.39.4 GR6: the literal
      *> "is placed in the conditional variable according to the rules for the VALUE clause"). Both are round
      *> trips: 8.8.4.5.3 GR3 makes the condition true exactly when the stored value is one of the condition's
      *> values, so SET <cond> TO TRUE followed by IF <cond> is an IDENTITY and any disagreement between the
      *> STORE and the TEST shows up as a FALSE on the line after the SET.
      *>
      *> The expected values are COMPUTED FROM THE RULES, not measured:
      *>   F  13.18.63.4 GR17 - "General rule 1 above applies" - and GR1: "If the usage of the subject of the
      *>      entry is float-short, float-long or float-extended, the actual value given to the item is an
      *>      approximation of the arithmetic value of the literal". 0.5 is exactly representable in a binary
      *>      floating-point format, so the approximation IS 0.5. The SET emitter used to scale the literal at
      *>      the item's Scale (zero for a float usage), which TRUNCATED the fraction: F held 0 and F-HALF was
      *>      false immediately after SET F-HALF TO TRUE. The condition TEST arm already read it as a native
      *>      double, which is why the two disagreed.
      *>   G  13.18.63.4 GR20 - "When a condition-name is referenced in a 'SET condition-name TO FALSE'
      *>      statement, the value of literal-4 from the FALSE phrase is placed in the associated
      *>      conditional-variable" - through the SAME recipe as the TRUE arm; the two arms differ only in
      *>      which literal they select. 8.3.3.6.4 GR2 repeats ALL "XY" to the variable's 5 character
      *>      positions and truncates from the right: XYXYX.
      *> The WHEN SET TO FALSE phrase and SET condition-name TO FALSE are both COBOL-2002 additions, as is
      *> USAGE FLOAT-LONG, which is why these legs live here and not in the 85 copy.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB560-COND-VALUE-2002.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-F USAGE FLOAT-LONG.
          88 F-HALF VALUE 0.5.
       01 WS-G PIC X(5).
          88 G-ON VALUE ALL "XY" WHEN SET TO FALSE IS "-----".
       PROCEDURE DIVISION.
           SET F-HALF TO TRUE
           DISPLAY "F=[" WS-F "]"
           IF F-HALF DISPLAY "F-TRUE" ELSE DISPLAY "F-FALSE" END-IF
           SET G-ON TO TRUE
           DISPLAY "G=[" WS-G "]"
           IF G-ON DISPLAY "G-TRUE" ELSE DISPLAY "G-FALSE" END-IF
           SET G-ON TO FALSE
           DISPLAY "GF=[" WS-G "]"
           IF G-ON DISPLAY "GF-TRUE" ELSE DISPLAY "GF-FALSE" END-IF
           GOBACK.
END PROGRAM PB560-COND-VALUE-2002.
*>--- test
*> id: pb502-value-range-alphabet-class-mismatch
*> rules: [GR-13.18.63.4-18]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR31 sentence 2: "If literal-2 and literal-3 or literal-5 and literal-6 are of class
      *> national, alphabet-name-1 shall reference an alphabet that defines a national collating sequence" -
      *> and, read with 12.3.6, its converse: the two alphabet domains are disjoint, so an ALPHANUMERIC
      *> THROUGH range may not name an alphabet declared FOR NATIONAL either. That is the direction the
      *> sibling negative pb398-range-alphabet-class-mismatch does NOT cover: it puts a NATIONAL range under
      *> an alphanumeric alphabet, on the EVALUATE arm. Here an ALPHANUMERIC range names NREV, which
      *> 12.3.7 declares FOR NATIONAL, so it defines no alphanumeric collating sequence for 14.7.8 GR2 to
      *> use (kb/Work PB502).
      *> AT 85 THE PROGRAM IS REFUSED TWICE OVER, WHICH IS WHY 85 IS OFF THE reject-at LINE. The
      *> ALPHABET ... FOR NATIONAL clause is itself a COBOL-2002 introduction (the national class; the
      *> compiler's own gate cites ISO 12.3.7, the SPECIAL-NAMES paragraph), so --std 85 emits
      *> COBOL0900 for the clause IN ADDITION TO the COBOL1999 below - measured, both. A case whose
      *> rejection at an edition has two independent causes witnesses neither cleanly, so the edition is
      *> left unclaimed rather than counted for this rule; the 85 leg of the phrase itself is carried by the
      *> sibling negatives pb502-value-range-alphabet-undeclared and -numeric-operands, which reject at 85
      *> on SR31 alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB502NEG3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET NREV FOR NATIONAL IS N"CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X VALUE "B".
           88 C-RANGE VALUE "A" THRU "C" IN NREV.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C-RANGE DISPLAY "IN" ELSE DISPLAY "OUT" END-IF
           STOP RUN.
*>--- test
*> id: pb502-value-range-alphabet-numeric-operands
*> rules: [GR-13.18.63.4-18]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR31 sentence 1: "Alphabet-name-1 may be specified only when the literals specified
      *> in the THROUGH phrase are of class alphanumeric or national." A NUMERIC condition-name range is
      *> ordered by 14.7.8 GR1 - "when the range of values is defined by numeric literals, the range of
      *> values includes literal-1, literal-2, and all algebraic values between literal-1 and literal-2" -
      *> which names no collating sequence at all, so there is nothing for the phrase to select.
      *> The VALUE-clause arm of the screen pb398-range-alphabet-numeric-operands pins on EVALUATE
      *> (14.9.13.3 SR3 is the same rule for the EVALUATE range); kb/Work PB502 - only the EVALUATE arm had
      *> a witness.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB502NEG2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-N PIC 9 VALUE 3.
           88 N-RANGE VALUE 1 THRU 9 IN AL.
       PROCEDURE DIVISION.
       MAIN-P.
           IF N-RANGE DISPLAY "IN" ELSE DISPLAY "OUT" END-IF
           STOP RUN.
*>--- test
*> id: pb502-value-range-alphabet-undeclared
*> rules: [GR-13.18.63.4-18]
*> portable: unverified
*>---
      *> ISO 13.18.63.3 SR31 names alphabet-name-1 in the VALUE clause, and 12.3.7 is where an alphabet-name
      *> is declared - the ALPHABET clause of SPECIAL-NAMES. A word that declares no alphabet supplies no
      *> collating sequence, so 14.7.8 GR2's "the collating sequence defined by that alphabet" has nothing
      *> to resolve to. The VALUE-clause arm of the same screen the sibling negative
      *> pb398-range-alphabet-undeclared pins on EVALUATE: 14.7.8 opens "this specification applies to
      *> THROUGH phrases specified in the VALUE clause and the EVALUATE statement", so one resolver answers
      *> both and BOTH arms need a witness (kb/Work PB502 - only the EVALUATE arm had one).
      *> Refused rather than quietly ordered natively: silently weighing a range in a sequence the program
      *> did not ask for is exactly the wrong answer PB502 recorded.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB502NEG1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X VALUE "C".
           88 C-RANGE VALUE "A" THRU "M" IN NO-SUCH-ALPHA.
       PROCEDURE DIVISION.
       MAIN-P.
           IF C-RANGE DISPLAY "IN" ELSE DISPLAY "OUT" END-IF
           STOP RUN.
*>--- test
*> id: pb5932_global_condition_range_in_alphabet
*> rules: [GR-13.18.63.4-18, GR-14.7.8-2, GR-13.18.27.4-1, GR-13.18.27.4-2, SR-14.9.13.3-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> A CONTAINER'S GLOBAL CONDITION-NAME KEEPS ITS IN PHRASE'S SEQUENCE IN EVERY CONTAINED PROGRAM
      *> kb/Work PB5932, review round 1 of listing step 6b slice 4. 13.18.27.4 GR1: "All condition-names
      *> associated with a global name are global names"; GR2: a statement in a program contained directly
      *> or indirectly within the program that describes a global name may reference that name without
      *> describing it again. 14.7.8 GR2: "when the IN alphabet-name phrase is specified, the collating
      *> sequence used for range evaluation is the collating sequence defined by that alphabet" - the
      *> alphabet the VALUE clause names, wherever the condition-name is tested.
      *> The carrier of OK's sequence is OUTER's. A contained program that tested OK read a carrier of its
      *> OWN instead: a position in OUTER's list read against the contained program's list named another
      *> alphabet's carrier (a silent wrong answer) or none (the compiler failed); before that, a lookup by
      *> name found nothing in a contained program that named no range of its own (native order).
      *>
      *> EXPECTED VALUES. ALPHABET AL IS "B" "A" assigns ascending positions in written order (12.3.7.4
      *> GR7 k): position(B)=0, position(A)=1, and every unspecified character a position above them. X
      *> holds "A", so `"B" THRU "A" IN AL` is 0 <= 1 <= 1 -> true. Under the native order the same range
      *> is inverted ("B" > "A") and 14.7.8 makes it empty -> false, so each OK line discriminates.
      *> ALPHABET AR IS "A" "B" "C" orders A=0, B=1, C=2: it gives each contained program a carrier of its
      *> own, made before OK is tested, whose order makes OK false if it is read in OK's place.
      *>   OUTER      IF OK                                          -> OUTER=IN
      *>   INNER1     names no range of its own; IF OK               -> INNER1=IN
      *>   INNER2     Y="B": "A" THRU "C" IN AR is 0 <= 1 <= 2       -> Y=IN;  IF OK -> INNER2=IN
      *>              V is of the GLOBAL type T, whose condition-name OK-T has OK's VALUE clause: the TYPE
      *>              clause's clone keeps the template's IN phrase, and X OF V = "A"   -> V=IN
      *>   INNERMOST  contained in INNER2 (GR2's "indirectly"); Z="A": "A" THRU "B" IN AR is
      *>              0 <= 0 <= 1                                    -> Z=IN;  IF OK -> INNERMOST=IN
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5932OUTER.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "B" "A"
           ALPHABET AR IS "A" "B" "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GLOBAL.
          05 X PIC X VALUE "A".
             88 OK VALUE "B" THRU "A" IN AL.
       01 T TYPEDEF GLOBAL.
          05 TX PIC X.
             88 OK-T VALUE "B" THRU "A" IN AL.
       PROCEDURE DIVISION.
       MAIN-P.
           IF OK DISPLAY "OUTER=IN" ELSE DISPLAY "OUTER=OUT" END-IF
           CALL "PB5932INNER1"
           CALL "PB5932INNER2"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5932INNER1.
       PROCEDURE DIVISION.
       INNER1-P.
           IF OK DISPLAY "INNER1=IN" ELSE DISPLAY "INNER1=OUT" END-IF
           GOBACK.
       END PROGRAM PB5932INNER1.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5932INNER2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X VALUE "B".
       01 V TYPE T.
       PROCEDURE DIVISION.
       INNER2-P.
           EVALUATE Y
               WHEN "A" THRU "C" IN AR  DISPLAY "Y=IN"
               WHEN OTHER               DISPLAY "Y=OUT"
           END-EVALUATE
           IF OK DISPLAY "INNER2=IN" ELSE DISPLAY "INNER2=OUT" END-IF
           MOVE "A" TO TX OF V
           IF OK-T OF V DISPLAY "V=IN" ELSE DISPLAY "V=OUT" END-IF
           CALL "PB5932INNERMOST"
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5932INNERMOST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Z PIC X VALUE "A".
       PROCEDURE DIVISION.
       INNERMOST-P.
           EVALUATE Z
               WHEN "A" THRU "B" IN AR  DISPLAY "Z=IN"
               WHEN OTHER               DISPLAY "Z=OUT"
           END-EVALUATE
           IF OK DISPLAY "INNERMOST=IN" ELSE DISPLAY "INNERMOST=OUT" END-IF
           GOBACK.
       END PROGRAM PB5932INNERMOST.
       END PROGRAM PB5932INNER2.
       END PROGRAM PB5932OUTER.
*>--- test
*> id: pb398_range_in_alphabet
*> rules: [GR-13.18.63.4-18, GR-14.7.8-2, SR-14.9.13.3-3, GR-14.9.13.4-2, GR-14.9.13.4-4, DOC-A.1-203]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 14.9.13.2's range-expression `[ IN alphabet-name-1 ]` + 14.9.13.3 SR3 + 14.7.8 GR2, over BOTH
      *> clauses the phrase is printed in - EVALUATE's selection object and the VALUE clause's condition-name
      *> list (13.18.63.2 formats 3 and 5) - because 14.7.8 opens by governing them in one sentence: "This
      *> specification applies to THROUGH phrases specified in the VALUE clause and the EVALUATE statement."
      *> 14.7.8 GR2: with no phrase "the collating sequence is defined by the implementor" (this compiler's
      *> default is the PROGRAM COLLATING SEQUENCE); "when the IN alphabet-name phrase is specified, the
      *> collating sequence used for range evaluation is the collating sequence defined by that alphabet".
      *> kb/Work PB398: the EVALUATE phrase had NO GRAMMAR (a raw parse error) and the VALUE clause's twin was
      *> PARSED AND DROPPED - a silent wrong answer.
      *>
      *> EXPECTED VALUES. Under ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA" the literal phrase assigns
      *> ascending positions in written order (12.3.7.4 GR7 k), so position(Z)=0 ... position(A)=25; hence
      *> position(M)=13 and position(C)=23. WS-C holds "C". AL is also the PROGRAM COLLATING SEQUENCE, which is
      *> what makes each line a DISCRIMINATOR rather than a coincidence:
      *>   A  `"M" THRU "A" IN AL`   -> 13 <= 23 <= 25                      -> true   -> IN
      *>   B  `"A" THRU "M" IN NAT-A` - NAT-A IS STANDARD-1, whose sequence is the native one (12.3.7.4 GR7 c),
      *>      so rule 2 puts this range under NATIVE order even though the PCS is AL:
      *>      'A'(x41) <= 'C'(x43) <= 'M'(x4D)                              -> true   -> IN
      *>   C  `"A" THRU "M"` with NO phrase -> rule 2's implementor arm = the PCS = AL, where "A"(25) collates
      *>      AFTER "M"(13): the range is inverted and 14.7.8 makes it EMPTY -> false  -> OUT
      *>   D  the VALUE-clause twin, `88 ... VALUE "M" THRU "A" IN AL`      -> true   -> IN
      *>   E  the same set with no phrase, `VALUE "A" THRU "M"`, is inverted under the PCS AL - a sequence the
      *>      compiler KNOWS, so 13.18.63.3 SR26 b) refuses it at compile time (COBOL2961, kb/Work PB552);
      *>      that leg lives in conformance:cases/13.18.63-VALUE/pb552-value-through-not-ascending.
      *>   F  a SINGLETON value in a clause that also names an alphabet is NOT governed by it - 14.7.8 is the
      *>      THROUGH phrase's specification and rule 2 names the sequence "used for RANGE evaluation", while a
      *>      singleton is compared by 8.8.4.5.3 GR2's ordinary relation rules (under the PCS). WS-C = "C" is
      *>      listed as a singleton beside the range "Z" THRU "M" IN AL (0..13), which excludes it (23)
      *>                                                                             -> true   -> YES
      *>   G  the NATIONAL half of SR3 ("if literal-3 or identifier-3 is of class national, alphabet-name-1
      *>      shall reference an alphabet that defines a national collating sequence"): under
      *>      ALPHABET NREV FOR NATIONAL IS N"CBA", position(C)=0 < position(B)=1 < position(A)=2, so the range
      *>      N"C" THRU N"A" contains N"B"                                  -> true   -> IN
      *>   H  the same national range with no phrase, under the NATIVE national sequence (no PROGRAM COLLATING
      *>      SEQUENCE FOR NATIONAL is declared, so D-N3's code-unit identity applies): N"C"(x43) > N"A"(x41),
      *>      an inverted range                                             -> false  -> OUT
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB398INALPH.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC-BOX PROGRAM COLLATING SEQUENCE AL.
       SPECIAL-NAMES.
           ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA"
           ALPHABET NAT-A IS STANDARD-1
           ALPHABET NREV FOR NATIONAL IS N"CBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC X VALUE "C".
           88 D-IN-AL     VALUE "M" THRU "A" IN AL.
           88 F-SINGLETON VALUE "C", "Z" THRU "M" IN AL.
       01 WS-NB PIC N VALUE N"B".
       PROCEDURE DIVISION.
       MAIN-P.
           EVALUATE WS-C
               WHEN "M" THRU "A" IN AL     DISPLAY "A=IN"
               WHEN OTHER                  DISPLAY "A=OUT"
           END-EVALUATE
           EVALUATE WS-C
               WHEN "A" THRU "M" IN NAT-A  DISPLAY "B=IN"
               WHEN OTHER                  DISPLAY "B=OUT"
           END-EVALUATE
           EVALUATE WS-C
               WHEN "A" THRU "M"           DISPLAY "C=IN"
               WHEN OTHER                  DISPLAY "C=OUT"
           END-EVALUATE
           IF D-IN-AL     DISPLAY "D=IN"  ELSE DISPLAY "D=OUT"  END-IF
           IF F-SINGLETON DISPLAY "F=YES" ELSE DISPLAY "F=NO"   END-IF
           EVALUATE WS-NB
               WHEN N"C" THRU N"A" IN NREV DISPLAY "G=IN"
               WHEN OTHER                  DISPLAY "G=OUT"
           END-EVALUATE
           EVALUATE WS-NB
               WHEN N"C" THRU N"A"         DISPLAY "H=IN"
               WHEN OTHER                  DISPLAY "H=OUT"
           END-EVALUATE
           GOBACK.
END PROGRAM PB398INALPH.
