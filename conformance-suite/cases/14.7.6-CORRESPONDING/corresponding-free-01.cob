*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: message-tag-move-corresponding
*> rules: [GR-14.7.6-4]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB4740 review R1-5 - 14.7.6 GR4: "Neither data item contains an OCCURS, REDEFINES, or RENAMES clause or is of
      *> class index, message-tag, object, or pointer." (cite.py --check 14.7.6 OK, rule 4.) A pair of subordinate items one
      *> of which is a message tag is therefore no corresponding pair, and MOVE CORRESPONDING leaves the tag alone while it
      *> moves the numeric pair. G1 and G2 are strongly typed groups of one type holding a tag (the placement 13.18.60.3 SR14
      *> permits). X OF G2 receives 5; the tag stays NULL.
      *> Derived: 5, then TAG NULL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MTCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 X PIC 9.
          05 T USAGE MESSAGE-TAG.
       01 G1 TYPE TG.
       01 G2 TYPE TG.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO X OF G1
           MOVE CORRESPONDING G1 TO G2
           DISPLAY X OF G2
           IF T OF G2 = NULL
              DISPLAY "TAG NULL"
           END-IF
           GOBACK.
END PROGRAM MTCORR.
*>--- test
*> id: pb391_corresponding_rule2_rule4_categories
*> rules: [GR-14.7.6-4, SR-14.9.25.3-13, GR-14.9.25.4-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB391. The 2002-and-later halves of ISO 1989:2023 14.7.6's CORRESPONDING rules, which the
      *> COBOL-85 fixture (85/pb391_corresponding_rule2_table16_85) cannot express.
      *>
      *> RULE 2 - "the resulting move is valid according to the rules for the MOVE statement" - over the
      *> categories 14.9.25.3 table 16 adds beyond the '85 set, read AS PRINTED:
      *>   National           -> National, National-edited        = Yes  NA2 becomes XYZ
      *>   Boolean            -> Boolean                          = Yes  BO2 becomes 1010
      *>   Numeric/Integer    -> Boolean                          = No   NB2 keeps 0000
      *>   Numeric/Noninteger -> National, National-edited        = No   NV2 keeps QQQ
      *> A refused pair is a SILENT non-selection, so the receiver keeps its prior content; MM proves the
      *> statement ran. 14.9.25.4 GR11 NOTE 5 is why the elementary national and boolean children are reached
      *> at all: "bit group items and national group items are processed as group items", so the binder
      *> descends into them and pairs their elementary members.
      *>
      *> RULE 4 - "Neither data item contains an OCCURS, REDEFINES, or RENAMES clause or is of class index,
      *> message-tag, object, or pointer." K is class pointer in both groups, so the namesake pair is NOT a
      *> corresponding pair and PK stays NULL while the alphanumeric sibling MP moves. Table 16 has no pointer
      *> row or column and therefore ADMITS a pointer x pointer pair - rule 4 is the only thing refusing it,
      *> which is exactly what CorrespondingRule2DriftTests pins. 13.18.60.3 SR14 is why the pointer sits
      *> under a STRONG type declaration: that is the one spelling legal below level 1.
      *>
      *> Before PB391 the binder answered rule 2 from a second, private, partial copy of table 16 whose sender
      *> switch ended `_ => false` and whose receiver axis was one boolean: NA2 and BO2 were silently DROPPED,
      *> NB2 read 1010 and NV2 read 035 - and the pointer pair was excluded only by that same `_ => false`
      *> accident, so deleting the copy without rule 4 would have copied a pointer silently.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB391CORRCAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PTRREC IS TYPEDEF STRONG.
          05 K USAGE POINTER.
          05 MP PIC X(3).
       01 G1.
          05 NA PIC N(3) VALUE N"XYZ".
          05 BO PIC 1(4) USAGE BIT VALUE B"1010".
          05 NB PIC 9(4) VALUE 1010.
          05 NV PIC 9(2)V9 VALUE 3.5.
          05 MM PIC X(3) VALUE "AAA".
       01 G2.
          05 NA PIC N(3) VALUE N"QQQ".
          05 BO PIC 1(4) USAGE BIT.
          05 NB PIC 1(4) USAGE BIT.
          05 NV PIC N(3) VALUE N"QQQ".
          05 MM PIC X(3) VALUE "BBB".
       01 P1 TYPE PTRREC.
       01 P2 TYPE PTRREC.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "AAA" TO MP OF P1.
           MOVE "BBB" TO MP OF P2.
           MOVE CORRESPONDING G1 TO G2.
           MOVE CORRESPONDING P1 TO P2.
           DISPLAY "NA2=[" NA OF G2 "]".
           DISPLAY "BO2=[" BO OF G2 "]".
           DISPLAY "NB2=[" NB OF G2 "]".
           DISPLAY "NV2=[" NV OF G2 "]".
           DISPLAY "MM2=[" MM OF G2 "]".
           DISPLAY "MP2=[" MP OF P2 "]".
           IF K OF P2 = NULL
              DISPLAY "PK2=[NULL]"
           ELSE
              DISPLAY "PK2=[SET]"
           END-IF.
           GOBACK.
END PROGRAM PB391CORRCAT.
*>--- test
*> id: pb1111_corresponding_unique_name_counts_ineligible_namesakes
*> rules: [GR-14.7.6-6]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB1111 - ISO 14.7.6 rule 6: a pair corresponds only if "the name
      *>   of each data item that satisfies the above conditions is unique
      *>   after application of the implied qualifiers". Uniqueness is of
      *>   the REFERENCE, so a namesake that rule 4 excludes (OCCURS,
      *>   REDEFINES) or that sits under a FILLER (no qualifier) still
      *>   defeats it.
      *> cite.py --check 14.7.6 "is unique after application of the
      *>   implied qualifiers" -> OK  14.7.6 6)
      *> Derivation (G1 -> G2, MOVE CORRESPONDING; G2 starts 0000):
      *>   DU   G1 has DU (elementary) and DU OCCURS 2 -> two items named
      *>        DU OF G1: ambiguous, not moved.
      *>   FF   G1 has FF and, under a FILLER REDEFINES FF, another FF
      *>        (a FILLER contributes no qualifier): ambiguous, not moved.
      *>   BB CC unique on both sides: BB=5 and CC=4 move.
      *>   G2 is BB DU FF CC = 5 0 0 4 -> 5004.
      *> The same shape on the receiving side (G2 twins) and under ADD
      *>   CORRESPONDING follows: ADD sums only the unique names BB, CC.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1111.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
          05 DU PIC 9 VALUE 1.
          05 DU PIC 9 OCCURS 2 VALUE 2.
          05 FF PIC 9 VALUE 3.
          05 FILLER REDEFINES FF.
             10 FF PIC 9.
          05 CC PIC 9 VALUE 4.
          05 BB PIC 9 VALUE 5.
       01 G2.
          05 BB PIC 9 VALUE 0.
          05 DU PIC 9 VALUE 0.
          05 FF PIC 9 VALUE 0.
          05 CC PIC 9 VALUE 0.
       01 G3.
          05 BB PIC 9 VALUE 1.
          05 CC PIC 9 VALUE 1.
          05 CC PIC 9 OCCURS 2 VALUE 1.
       PROCEDURE DIVISION.
           MOVE CORRESPONDING G1 TO G2
           DISPLAY G2
           ADD CORRESPONDING G1 TO G3
           DISPLAY BB OF G3
           GOBACK.
END PROGRAM PB1111.
