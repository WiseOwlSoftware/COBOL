      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb421_move_general_formats
      *> rules: [FMT-14.9.25.2, 1985-FMT-VI.6.19.2]
      *> accept: [85]
      *>---
      *> kb/Work PB421 — EVERY SPELLING §2023:14.9.25.2's TWO GENERAL FORMATS ADMIT. `moveReceivingPhrase` carried a
      *> second alternative that composed with `MOVE moveSendingOperand moveReceivingPhrase` to admit
      *> `MOVE <sending-operand> CORRESPONDING id-3 TO id-4`, a shape NEITHER format prints; deleting it could
      *> have taken a legal spelling with it, and this is that guard. The printed formats (PDF page 694):
      *>   Format 1:  MOVE { identifier-1 | literal-1 } TO { identifier-2 } ...
      *>   Format 2:  MOVE { CORRESPONDING | CORR } identifier-3 TO identifier-4
      *> Exercised: a data item and a literal in the sending position; a function-identifier there (8.4.3.1.2
      *> Format 1 makes a function-identifier an identifier); the Format-1 receiving list with and without a
      *> comma separator; and BOTH spellings of the Format-2 keyword, which 14.9.25.3 rule 11 makes equivalent.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB421FMT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A  PIC X(4) VALUE "ABCD".
       01 B  PIC X(4).
       01 C  PIC X(4).
       01 D  PIC X(4).
       01 E  PIC X(4).
       01 G1.
          05 F1 PIC X(3) VALUE "XYZ".
          05 F2 PIC X(3) VALUE "PQR".
       01 G2.
          05 F1 PIC X(3).
          05 F9 PIC X(3).
       01 G3.
          05 F2 PIC X(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE A TO B C.
           MOVE "WXYZ" TO D, E.
           MOVE FUNCTION UPPER-CASE("ab") TO C.
           MOVE CORRESPONDING G1 TO G2.
           MOVE CORR G1 TO G3.
           DISPLAY "B=" B.
           DISPLAY "C=" C.
           DISPLAY "D=" D.
           DISPLAY "E=" E.
           DISPLAY "G2F1=" F1 OF G2 " G2F9=" F9 OF G2.
           DISPLAY "G3F2=" F2 OF G3.
           EXIT PROGRAM.
       END PROGRAM PB421FMT.
      *>--- test
      *> id: pb5386_move_property_refmod_function
      *> rules: [GR-14.9.25.4-1]
      *> accept: [2002, 2014, 2023]
      *>---
      *> kb/Work PB5386, review R1-1. A receiving object property whose
      *> reference modifier holds a function carries two brackets: the
      *> property's (identifier-3 and the GET/SET of ISO 2023
      *> 8.4.3.9.4 GR1, GR2) and the one that evaluates the modifier
      *> where MOVE identifies the receiver (14.9.25.4 GR1). The
      *> property's encloses the other: NM OF AR(1) (FUNCTION
      *> INTEGER(K):2) with K = 2 replaces positions 2-3 of "ABCDEF",
      *> and the compiler once refused to emit it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5386PR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB5386PC
           PROPERTY NM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 RT TYPEDEF STRONG.
          05 AR USAGE OBJECT REFERENCE PB5386PC OCCURS 2.
       01 R TYPE RT.
       01 K PIC 9 VALUE 2.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB5386PC "NEW" RETURNING AR(1)
           MOVE "QQ" TO NM OF AR(1) (FUNCTION INTEGER(K):2)
           DISPLAY "[" NM OF AR(1) "]"
           GOBACK.
       END PROGRAM PB5386PR.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB5386PC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE
           CLASS PB5386PC.
       IDENTIFICATION DIVISION.
       OBJECT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NM PIC X(6) VALUE "ABCDEF" PROPERTY.
       PROCEDURE DIVISION.
       END OBJECT.
       END CLASS PB5386PC.
      *>--- test
      *> id: pb5386_move_receiver_identified_at_store
      *> rules: [GR-14.9.25.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5386. "Item identification for identifier-2 is
      *> performed immediately before the data is moved to the
      *> respective data item" (ISO 14.9.25.4 GR1; 1985 VI.6.19.4
      *> GR2: "Any length evaluation or subscripting associated with
      *> identifier-2 is evaluated immediately before the data is
      *> moved"). I is in a record a REDEFINES shares, so its value
      *> is read through the shared area, the subscript form that was
      *> evaluated once before the statement ran: MOVE 2 TO I, WE (I)
      *> stored into WE (1). Each receiver is identified after the
      *> receivers before it are stored, so WE (2) receives 2, and in
      *> the second MOVE WE (1) is stored before I changes and WF (3)
      *> after it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5386MV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A.
           05 I PIC 9 VALUE 1.
       01  B REDEFINES A PIC X.
       01  WT.
           05 WE PIC 9 OCCURS 3 VALUE 0.
       01  WU.
           05 WF PIC 9 OCCURS 3 VALUE 0.
       PROCEDURE DIVISION.
       P1.
           MOVE 2 TO I, WE (I).
           DISPLAY "WT[" WT "] I=" A.
           MOVE 1 TO I. MOVE ZERO TO WT.
           MOVE 3 TO WE (I), I, WF (I).
           DISPLAY "WT[" WT "] WU[" WU "] I=" A.
           EXIT PROGRAM.
       END PROGRAM PB5386MV.
      *>--- test
      *> id: pb5678_move_edited_sender_multi_receiver
      *> rules: [GR-14.9.25.4-1]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB5678. §2023:14.9.25.4 GR1 - "Literal-1 or the
      *>   content of the data item referenced by identifier-1 is
      *>   moved to the data item referenced by each identifier-2 in
      *>   the order specified." (cite.py: OK). The CONTENT of an
      *>   alphanumeric-edited sender is the characters it holds, the
      *>   inserted B blank and / slash included; the same sentence
      *>   is §1985:VI.6.19.4 GR2 and §2002:14.8.24.3 GR1. A second
      *>   receiving operand makes the implementor's intermediate
      *>   result item hold the sender, and that intermediate must
      *>   hold the characters as they are: a copy that applies the
      *>   sender's insertion editing again stores "A" (SXE) and
      *>   "A//" (SXS). Each leg fails on that.
      *>   SXE PIC XBX holds "A B"; SXS PIC X/X holds "A/B".
      *>   1 one receiver: [A B  ] (the control, no intermediate).
      *>   2 two receivers: [A B  ][A B  ], each the content padded
      *>     with spaces to the receiver's five positions (GR4 a).
      *>   3 SXS to two receivers: [A/B  ][A/B  ].
      *>   4 three receivers, the middle one a group of five
      *>     characters: every receiver gets the content.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5678A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SXE  PIC XBX  VALUE "A B".
       01 SXS  PIC X/X  VALUE "A/B".
       01 RX   PIC X(5).
       01 RX2  PIC X(5).
       01 RG.
          05 RGC PIC X(5).
       01 RX3  PIC X(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE SXE TO RX
           DISPLAY "1 [" RX "]"
           MOVE SXE TO RX RX2
           DISPLAY "2 [" RX "][" RX2 "]"
           MOVE SXS TO RX RX2
           DISPLAY "3 [" RX "][" RX2 "]"
           MOVE SXE TO RX RG RX3
           DISPLAY "4 [" RX "][" RGC "][" RX3 "]"
           EXIT PROGRAM.
       END PROGRAM PB5678A.
      *>--- test
      *> id: pb5185_move_corresponding_subscript_frozen
      *> rules: [GR-14.9.25.4-11]
      *> accept: [2002, 2014, 2023]
      *>---
      *> §2023:14.9.25.4 GR11 (MOVE, Format 2): the results are those of separate
      *> MOVE statements "except that if subscripting is specified for
      *> identifier-3 or identifier-4, the subscript value used is that
      *> resulting from the evaluation of the subscript at the start of the
      *> execution of the statement." TBL holds A(1,1)=22, A(1,2)=85,
      *> A(2,1)=57, A(2,2)=66, and I OF B and J OF B start at 1. Both pairs
      *> read A(1,1) although the first pair stores into I OF B, so B is "22".
      *> A compiler that re-evaluates the subscripts per pair prints "27".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5185B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  TBL.
           05  R OCCURS 2 TIMES.
               10  A OCCURS 2 TIMES.
                   15  I  PIC 9.
                   15  J  PIC 9.
       01  B.
           05  I  PIC 9.
           05  J  PIC 9.
       PROCEDURE DIVISION.
       P1.
           MOVE "22855766" TO TBL.
           MOVE 1 TO I OF B.
           MOVE 1 TO J OF B.
           MOVE CORRESPONDING A (I OF B, J OF B) TO B.
           DISPLAY B.
           GOBACK.
       END PROGRAM PB5185B.
      *>--- test
      *> id: pb430_gr4_no_conversion
      *> rules: [GR-14.9.25.4-4, FMT-13.18.45.2, 1985-FMT-VI.5.11.2]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 14.9.25.4 GR4 - the elementary-vs-group decision and its no-conversion clause
      *> (kb/Work PB430).  GR4: "Any move in which the sending operand is either a literal or an elementary
      *> item and the receiving item is an elementary item is an elementary move." and "Any move that is not
      *> an elementary move, and does not reference a variable-length group, is treated exactly as if it were
      *> an alphanumeric to alphanumeric elementary move, except that there is no conversion of data from one
      *> form of internal representation to another."  Both sentences are measured, on BOTH operand sides.
      *> COBOL-85 is the introducing edition: every rule used here is in the 1985 standard, and the
      *> divergences this pins were silent wrong answers at all four editions.
      *>
      *> (1) A LEVEL-66 RENAMES ... THROUGH ALIAS IS A GROUP ITEM.  13.18.45.4 GR2: "When the THROUGH phrase
      *>     is specified, data-name-1 defines an alphanumeric group item that includes all elementary items
      *>     starting with data-name-2 ..."  So a MOVE from it is NOT an elementary move, and the receiver's
      *>     EDITING - which GR6 confines to valid elementary moves - does not apply: the two characters are
      *>     moved as alphanumeric to alphanumeric and space-filled on the right in the 3-position receiver.
      *>     THRU-SEND and TWIN-SEND are the same KIND of thing under GR2 and must agree.  Both [45 ].
      *> (2) THE CONTROL, 13.18.45.4 GR1: "When the THROUGH phrase is not specified, all of the data
      *>     attributes of data-name-2 become the data attributes of data-name-1" - so the alias of an
      *>     ELEMENTARY item is elementary, the move IS an elementary move, and the receiver edits: the
      *>     alphanumeric sender is treated as an unsigned integer 45 and PIC ZZ9 renders it [ 45].
      *> (3) THE SAME DECISION ON THE RECEIVING SIDE.  GR4's first sentence needs BOTH operands elementary,
      *>     so a THROUGH alias RECEIVER makes the move non-elementary too.  GR6 a) drops the operational
      *>     sign only "when an alphanumeric ... data item is a receiving operand" in a valid ELEMENTARY
      *>     move, so the group receiver keeps the DISPLAY overpunch: -123 in PIC S9(3) is 12L in this
      *>     implementation's zoned representation (docs/CONFORMANCE.md A.1 sign convention), and the alias
      *>     receiver must store exactly what the structurally-identical group receiver stores.  Both [12L  ].
      *> (4) "THERE IS NO CONVERSION OF DATA FROM ONE FORM OF INTERNAL REPRESENTATION TO ANOTHER."  A
      *>     PACKED-DECIMAL elementary item sent INTO a group must deposit the same representation bytes it
      *>     contributes when it is sent AS PART OF a group - 13.18.60.4 leaves that representation to the
      *>     implementor (docs/CONFORMANCE.md items 205-215: BCD, trailing sign nibble, 3 bytes for PIC
      *>     9(4) COMP-3), and whatever it is, the two directions of the same clause must agree.  Rendering
      *>     it as zoned DISPLAY digits is a conversion, and it also makes the item occupy 4 character
      *>     positions where its representation occupies 3.  NOCONV=AGREES.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB430-GR4-NO-CONVERSION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-SPAN.
          05 WS-A  PIC X VALUE "4".
          05 WS-B  PIC X VALUE "5".
          05 WS-C  PIC X VALUE "Z".
       66 WS-THRU RENAMES WS-A THRU WS-B.
       01 WS-TWIN.
          05 WS-T1 PIC X VALUE "4".
          05 WS-T2 PIC X VALUE "5".
       01 WS-FLAT.
          05 WS-D  PIC X(2) VALUE "45".
       66 WS-NOTHRU RENAMES WS-D.
       01 WS-ED PIC ZZ9.
       01 WS-RCV.
          05 WS-RA PIC X(3) VALUE "---".
          05 WS-RB PIC X(2) VALUE "--".
       66 WS-RTHRU RENAMES WS-RA THRU WS-RB.
       01 WS-GRCV.
          05 WS-GA PIC X(3) VALUE "---".
          05 WS-GB PIC X(2) VALUE "--".
       01 WS-SGN PIC S9(3) VALUE -123.
       01 WS-PKG.
          05 WS-P  PIC 9(4) COMP-3 VALUE 1234.
       01 WS-IMG1 PIC X(6).
       01 WS-IMG2.
          05 WS-IMG2A PIC X(6).
       PROCEDURE DIVISION.
       MAIN.
           MOVE WS-THRU TO WS-ED.
           DISPLAY "THRU-SEND=[" WS-ED "]".
           MOVE WS-TWIN TO WS-ED.
           DISPLAY "TWIN-SEND=[" WS-ED "]".
           MOVE WS-NOTHRU TO WS-ED.
           DISPLAY "NOTHRU-SEND=[" WS-ED "]".
           MOVE WS-SGN TO WS-RTHRU.
           DISPLAY "THRU-RECV=[" WS-RA WS-RB "]".
           MOVE WS-SGN TO WS-GRCV.
           DISPLAY "GRP-RECV=[" WS-GA WS-GB "]".
           MOVE WS-PKG TO WS-IMG1.
           MOVE WS-P TO WS-IMG2.
           IF WS-IMG1 = WS-IMG2A
               DISPLAY "NOCONV=AGREES"
           ELSE
               DISPLAY "NOCONV=DIFFERS"
           END-IF.
           EXIT PROGRAM.
       END PROGRAM PB430-GR4-NO-CONVERSION.
      *>--- test
      *> id: pb3512_group_sender_national_bit_slice
      *> rules: [GR-14.9.25.4-4, GR-8.4.3.3.4-6, GR-13.18.29.4-1, GR-13.18.29.4-2]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3512 (branch review R1-1, R1-2). A GROUP sender into a
      *> national or bit receiver is ISO §2023:14.9.25.4 GR4's group move:
      *>   cite.py --check 14.9.25.4 "there is no conversion of data
      *>   from one form of internal representation to another"
      *>   -> OK  §2023:14.9.25.4 GR4  (General rules)
      *>   cite.py --check 14.9.25.4 "Bit group items and national group
      *>   items are treated as elementary items in the MOVE statement"
      *>   -> OK  §2023:14.9.25.4 GR4  (General rules)
      *> so the receiver's STORAGE takes the sending group's bytes and
      *> its national / boolean value is read from them (design D-N8).
      *> A reference-modified receiver is an elementary item too:
      *>   cite.py --check 8.4.3.3.4 "The unique data item is considered
      *>   to be an elementary data item without the JUSTIFIED clause"
      *>   -> OK  §2023:8.4.3.3.4 GR6  (General rules)
      *> and a national / bit GROUP is that elementary item's usage:
      *>   cite.py --check 13.18.29.4 "a national group is treated as
      *>   though it were an elementary data item of usage national"
      *>   -> OK  §2023:13.18.29.4 GR2b  (General rules)
      *>   cite.py --check 13.18.29.4 "treated as though it were an
      *>   elementary data item of usage bit"
      *>   -> OK  §2023:13.18.29.4 GR1b  (General rules)
      *> Usage national, usage bit and GROUP-USAGE are new in ISO 2002,
      *> so the test starts there. The sending bytes are the native
      *> alphanumeric codes ("A" = X"41"), a national position is two
      *> UTF-16BE bytes (D-N1), so four sending bytes fill exactly two
      *> national positions and one byte fills eight bit positions.
      *> EXPECTED OUTPUT, derived line by line (every receiver starts
      *> all N"*" or all B"0"; AG is "ABCD", A1 is "A"):
      *>   E  AG into N6(2:2), an elementary national slice: N6(2:2) =
      *>      NX"41424344", N6(1:1) = N"*", N6(4:3) = N"***": T.
      *>      (Before the fix: N"AB", each byte one national character.)
      *>   G  AG into NG(1:2), a national GROUP's slice: NG(1:2) =
      *>      NX"41424344", NG(3:2) = N"**": T.
      *>   W  AG into the whole national group NW: NW = NX"41424344": T.
      *>   B  A1 into BE(1:8), an elementary bit slice: B"01000001": T.
      *>   K  A1 into BG(1:8), a bit GROUP's slice: B"01000001": T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3512RMGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AG.
          05 AG1 PIC X(4) VALUE "ABCD".
       01 A1.
          05 A11 PIC X(1) VALUE "A".
       01 N6 PIC N(6) VALUE ALL N"*".
       01 NG GROUP-USAGE NATIONAL.
          05 NG1 PIC N(2) VALUE ALL N"*".
          05 NG2 PIC N(2) VALUE ALL N"*".
       01 NW GROUP-USAGE NATIONAL.
          05 NW1 PIC N(2) VALUE ALL N"*".
       01 BE PIC 1(8) USAGE BIT VALUE B"00000000".
       01 BG GROUP-USAGE BIT.
          05 BG1 PIC 1(8) VALUE B"00000000".
       PROCEDURE DIVISION.
           MOVE AG TO N6(2:2)
           IF N6(2:2) = NX"41424344" AND N6(1:1) = N"*"
              AND N6(4:3) = N"***"
              DISPLAY "E T" ELSE DISPLAY "E F" END-IF
           MOVE AG TO NG(1:2)
           IF NG(1:2) = NX"41424344" AND NG(3:2) = N"**"
              DISPLAY "G T" ELSE DISPLAY "G F" END-IF
           MOVE AG TO NW
           IF NW = NX"41424344" DISPLAY "W T" ELSE DISPLAY "W F" END-IF
           MOVE A1 TO BE(1:8)
           IF BE = B"01000001" DISPLAY "B T" ELSE DISPLAY "B F" END-IF
           MOVE A1 TO BG(1:8)
           IF BG = B"01000001" DISPLAY "K T" ELSE DISPLAY "K F" END-IF
           GOBACK.
       END PROGRAM PB3512RMGRP.
      *>--- test
      *> id: pb3512_signed_sender_refmod_receiver
      *> rules: [GR-14.9.25.4-6]
      *> accept: [85, 2002, 2014, 2023]
      *>---
      *> kb/Work PB3512. A MOVE of a SIGNED NUMERIC sender into a
      *> REFERENCE-MODIFIED alphanumeric receiver does not move the
      *> operational sign, exactly as the same MOVE into the whole item.
      *> ISO §2023:8.4.3.3.4 GR6 makes the slice an elementary item:
      *>   cite.py --check 8.4.3.3.4 "The unique data item is considered
      *>   to be an elementary data item without the JUSTIFIED clause."
      *>   -> OK  §2023:8.4.3.3.4 GR6  (General rules)
      *> so the move is §2023:14.9.25.4 GR6a's elementary move:
      *>   cite.py --check 14.9.25.4 "If the sending operand is described
      *>   as being signed numeric, the operational sign is not moved; if
      *>   the operational sign occupies a separate character position,
      *>   that character is not moved and the size of the sending operand
      *>   is considered to be one less than its actual size."
      *>   -> OK  §2023:14.9.25.4 GR6  (General rules)
      *> and the receiving alignment is §2023:14.6.8's: left-justified, space
      *> filled, truncated on the right. Before the fix every slice took
      *> one arm before the sender's category was asked and received the
      *> sender's STORED form: B [246H ], C [-1234], D [-1357], E [-42  ].
      *> EXPECTED OUTPUT, derived line by line (the sender digits only):
      *>   A  S9(4) 2468 into the WHOLE X(5): the control, [2468 ].
      *>   B  the same sender into X5(1:5): the operational sign is not
      *>      moved, so [2468 ].
      *>   C  PACKED-DECIMAL -1234: the usage differs, so it is converted
      *>      to the receiver's representation, sign not moved: [1234 ].
      *>   D  SIGN LEADING SEPARATE -1357: the sign character is not moved
      *>      and the size is four, so [1357 ].
      *>   E  the signed literal -42: [42   ].
      *>   F  SIGN TRAILING SEPARATE -55 into X8(2:5): size four, [0055 ]
      *>      into positions 2-6 of an all-'*' item: [*0055 **].
      *>   J  -2468 into a JUSTIFIED RIGHT item's slice (2:4): the slice
      *>      has no JUSTIFIED clause and its size is four: [*2468*].
      *>   K  -2468 into a 2-position slice: truncated on the right, the
      *>      sign not moved: [24******].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3512RMSIGN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S4 PIC S9(4) VALUE 2468.
       01 SN PIC S9(4) VALUE -2468.
       01 P4 PIC S9(4) USAGE PACKED-DECIMAL VALUE -1234.
       01 L4 PIC S9(4) SIGN LEADING SEPARATE VALUE -1357.
       01 T4 PIC S9(4) SIGN TRAILING SEPARATE VALUE -55.
       01 X5 PIC X(5).
       01 X8 PIC X(8).
       01 XJ PIC X(6) JUSTIFIED RIGHT.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           MOVE S4 TO X5
           DISPLAY "A [" X5 "]"
           MOVE S4 TO X5(1:5)
           DISPLAY "B [" X5 "]"
           MOVE P4 TO X5(1:5)
           DISPLAY "C [" X5 "]"
           MOVE L4 TO X5(1:5)
           DISPLAY "D [" X5 "]"
           MOVE -42 TO X5(1:5)
           DISPLAY "E [" X5 "]"
           MOVE ALL "*" TO X8
           MOVE T4 TO X8(2:5)
           DISPLAY "F [" X8 "]"
           MOVE ALL "*" TO XJ
           MOVE SN TO XJ(2:4)
           DISPLAY "J [" XJ "]"
           MOVE ALL "*" TO X8
           MOVE SN TO X8(1:2)
           DISPLAY "K [" X8 "]"
           EXIT PROGRAM.
       END PROGRAM PB3512RMSIGN.
      *>--- test
      *> id: pb5852_move_sign_of_numeric_value_2023
      *> rules: [GR-14.9.25.4-6]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB5852 - the sign of a MOVE whose result truncates to
      *> zero. §1985:VI.6.19.4 GR4b.1 (cite.py: OK): "When a signed
      *> numeric item is the receiving item, the sign of the sending
      *> operand is placed in the receiving item", so at 85 a negative
      *> sender whose digits all truncate away stores a NEGATIVE zero.
      *> §2023:14.9.25.4 GR6d.2.a (cite.py: OK): "the sign of the
      *> numeric value shall be represented in the receiving operand",
      *> the value after truncation, zero: at 2023 the zero is positive.
      *> The 85 twin is VI.6.19@1985-MOVE-STATEMENT/
      *> pb5852_move_sign_of_sending_operand. DERIVATION, line by line
      *> (2023's result in parentheses, which this test expects):
      *>  LIT->L, S3->L: -100 into S99 SIGN LEADING SEPARATE keeps the
      *>   digits 00 and, at 85, the sender's minus: -00 (2023: +00).
      *>  S3->T: the trailing separate sign: 00- (2023: 00+).
      *>  S3->P: a plain S99 over-punches its last digit (the default
      *>   IBM convention, DOC-A.1-177): negative zero is 0} (2023: 0{),
      *>   shown through the REDEFINES X as characters.
      *>  S1->L: -1 is not truncated: -01 at both editions.
      *>  L->L4: L holds -00; moved on, the SENDING OPERAND is negative,
      *>   so L4 is -00 at 85 (the value is zero: +00 at 2023).
      *>  LOW->L3: -0.4 truncates on the right (GR4b alignment): -00 at
      *>   85, +00 at 2023.
      *>  S3->U: an unsigned receiver takes "the absolute value of the
      *>   sending operand" and no sign (GR4b2): 00 at both.
      *>  POS->L5: a positive sender truncated to zero: +00 at both.
      *>  LIT-0: a literal is its value, "the algebraic quantity
      *>   represented by the characters" (§1985:IV.4.2.2.2.2 GR4,
      *>   cite.py: OK), and zero has no sign to place: +00 at both.
      *>  INIT: INITIALIZE REPLACING moves -100 by "an implicit MOVE
      *>   statement" (§1985:VI.6.17.4 GR2b, cite.py: OK): -00 at 85.
      *>  FILE: a group holding -00 and 00- is written and read back as
      *>   characters (a group move, GR5): -0000- at 85, +0000+ at 2023;
      *>   FILE->L5 moves the read field on: -00 at 85.
      *>  A negative zero's VALUE is zero: "Zero is considered a unique
      *>   value regardless of the sign" (§1985:VI.6.3.1.1.1, cite.py:
      *>   OK), so L = 0 holds; the sign condition calls an operand
      *>   "negative if its value is less than zero" (§1985:VI.6.3.1.5,
      *>   cite.py: OK), so L is ZERO and neither NEGATIVE nor POSITIVE.
      *>  COMPUTE C = L stores "the value of the arithmetic expression"
      *>   (§1985:VI.6.8.4 GR2, cite.py: OK), zero, whose sign is
      *>   positive: +00; ADD 1 TO L adds 1 to zero: +01. Both editions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5852M3.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SFILE ASSIGN TO "pb5852.dat"
               ORGANIZATION IS SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  SFILE.
       01  SREC        PIC X(6).
       WORKING-STORAGE SECTION.
       01  L           PIC S99 SIGN LEADING SEPARATE.
       01  T           PIC S99 SIGN TRAILING SEPARATE.
       01  P           PIC S99.
       01  X REDEFINES P PIC XX.
       01  S3          PIC S999 VALUE -100.
       01  S1          PIC S99 VALUE -1.
       01  L3          PIC S99 SIGN LEADING SEPARATE.
       01  L4          PIC S99 SIGN LEADING SEPARATE.
       01  L5          PIC S99 SIGN LEADING SEPARATE.
       01  U           PIC 99.
       01  G.
           05  G-L     PIC S99 SIGN LEADING SEPARATE.
           05  G-T     PIC S99 SIGN TRAILING SEPARATE.
       01  G2.
           05  G2-L    PIC S99 SIGN LEADING SEPARATE.
           05  G2-T    PIC S99 SIGN TRAILING SEPARATE.
       01  INI.
           05  INI-L   PIC S99 SIGN LEADING SEPARATE.
       01  C           PIC S99 SIGN LEADING SEPARATE.
       PROCEDURE DIVISION.
       P0.
           MOVE -100 TO L.
           DISPLAY "LIT->L  [" L "]".
           MOVE S3 TO L.
           DISPLAY "S3->L   [" L "]".
           MOVE S3 TO T.
           DISPLAY "S3->T   [" T "]".
           MOVE S3 TO P.
           DISPLAY "S3->P   [" X "]".
           MOVE S1 TO L.
           DISPLAY "S1->L   [" L "]".
           MOVE S3 TO L.
           MOVE L TO L4.
           DISPLAY "L->L4   [" L4 "]".
           MOVE -0.4 TO L3.
           DISPLAY "LOW->L3 [" L3 "]".
           MOVE S3 TO U.
           DISPLAY "S3->U   [" U "]".
           MOVE 100 TO L5.
           DISPLAY "POS->L5 [" L5 "]".
           MOVE -0 TO L5.
           DISPLAY "LIT-0   [" L5 "]".
           INITIALIZE INI REPLACING NUMERIC DATA BY -100.
           DISPLAY "INIT    [" INI-L "]".
           MOVE S3 TO G-L G-T.
           OPEN OUTPUT SFILE.
           WRITE SREC FROM G.
           CLOSE SFILE.
           OPEN INPUT SFILE.
           READ SFILE INTO G2 AT END DISPLAY "NO RECORD".
           CLOSE SFILE.
           DISPLAY "FILE    [" G2 "]".
           MOVE G2-L TO L5.
           DISPLAY "FILE->L5[" L5 "]".
           IF L = 0 DISPLAY "L = 0" ELSE DISPLAY "L NOT = 0".
           IF L IS ZERO DISPLAY "L ZERO" ELSE DISPLAY "L NOT ZERO".
           IF L IS NEGATIVE DISPLAY "L NEGATIVE"
               ELSE DISPLAY "L NOT NEGATIVE".
           IF L IS POSITIVE DISPLAY "L POSITIVE"
               ELSE DISPLAY "L NOT POSITIVE".
           COMPUTE C = L.
           DISPLAY "COMPUTE [" C "]".
           ADD 1 TO L.
           DISPLAY "ADD 1   [" L "]".
           GOBACK.
       END PROGRAM PB5852M3.
      *>--- test
      *> id: pb3512_numeric_sender_national_slice
      *> rules: [GR-14.9.25.4-6, GR-8.4.3.3.4-6]
      *> accept: [2002, 2014, 2023]
      *> portable: unverified
      *>---
      *> kb/Work PB3512, the NATIONAL receiver. A reference-modified
      *> national item is an elementary item of class and category
      *> national (ISO §2023:8.4.3.3.4 GR6, base case):
      *>   cite.py --check 8.4.3.3.4 "The unique data item has the same
      *>   class, category, and usage as that defined for identifier-1"
      *>   -> OK  §2023:8.4.3.3.4 GR6  (General rules)
      *> so a MOVE into it is §2023:14.9.25.4 GR6's elementary move, as a
      *> MOVE into the whole national item is:
      *>   cite.py --check 14.9.25.4 "Any necessary conversion from
      *>   alphanumeric character to national character representation
      *>   shall be performed, before any alignment"
      *>   -> OK  §2023:14.9.25.4 GR6  (General rules)
      *>   cite.py --check 14.9.25.4 "If the sending operand is
      *>   described as being signed numeric, the operational sign is
      *>   not moved"  -> OK  §2023:14.9.25.4 GR6  (General rules)
      *> Usage national is new in ISO 2002, so the test starts there.
      *> The device form of a national item is the implementor's
      *> (§2023:14.9.11.4 GR1), so each result is compared with the national
      *> literal the rules derive and the relation's truth is shown.
      *> EXPECTED OUTPUT, derived line by line (N6 starts all '*'):
      *>   N  S9(4) -2468 into N6(1:5): the digits only, space filled,
      *>      N6 = N"2468 *": T. (Before the fix the sign moved.)
      *>   M  "AB" into N6(2:3), converted to national and space
      *>      filled: N6 = N"2AB  *": T.
      *>   L  SIGN LEADING SEPARATE -1357 into N6(2:4): the sign
      *>      character is not moved, the size is four: N"21357*": T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3512RMNAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SN PIC S9(4) VALUE -2468.
       01 L4 PIC S9(4) SIGN LEADING SEPARATE VALUE -1357.
       01 N6 PIC N(6) VALUE ALL N"*".
       PROCEDURE DIVISION.
           MOVE SN TO N6(1:5)
           IF N6 = N"2468 *" DISPLAY "N T" ELSE DISPLAY "N F" END-IF
           MOVE "AB" TO N6(2:3)
           IF N6 = N"2AB  *" DISPLAY "M T" ELSE DISPLAY "M F" END-IF
           MOVE L4 TO N6(2:4)
           IF N6 = N"21357*" DISPLAY "L T" ELSE DISPLAY "L F" END-IF
           GOBACK.
       END PROGRAM PB3512RMNAT.
      *>--- test
      *> id: move-index-name
      *> rules: [SR-14.9.25.3-1]
      *> portable: unverified
      *>---
      *> kb/Work R16 - MOVE is none of 13.18.38.3 r7's five index-name contexts; the numeric-receiver
      *> form SILENTLY computed before (the same judgment COBOL0809 applies to class-index DATA items).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R16NEGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TB.
          05 TE OCCURS 3 TIMES INDEXED BY IX.
             10 TK PIC X(3).
       01 N PIC 9(4).
       PROCEDURE DIVISION.
           SET IX TO 2.
           MOVE IX TO N.
           STOP RUN.
      *>--- test
      *> id: l1_move_corr_equivalence
      *> rules: [SR-14.9.25.3-11]
      *> accept: [85, 2002, 2023]
      *>---
      *> ISO §2023:14.9.25.3 SR11 MOVE statement (FORMAT 2) — "The words CORR and CORRESPONDING are
      *> equivalent."
      *>   python scripts/spec/cite.py --check 14.9.25.3 "The words CORR and CORRESPONDING are
      *>   equivalent."  ->  OK  §2023:14.9.25.3 SR11  (Syntax rules)
      *>
      *> DERIVATION. SR11 makes the two words ONE word, so a Format-2 MOVE written with CORR and the
      *> same statement written with CORRESPONDING have the same meaning and §2023:14.9.25.4 GR11 applies
      *> to both identically:
      *>   python scripts/spec/cite.py --check 14.9.25.4 "The results are the same as if the user
      *>   had referred to each pair of corresponding identifiers in separate MOVE statements"
      *>   ->  OK  §2023:14.9.25.4 GR11  (General rules)
      *> The pairs themselves come from §2023:14.7.6, CORRESPONDING phrase: a pair corresponds when the
      *> two items "have the same data-name and the same qualifiers, if any, up to, but not
      *> including, D1 and D2" (rule 1), at least one is elementary and the resulting move is valid
      *> (rule 2), and neither carries OCCURS / REDEFINES / RENAMES (rule 4). So:
      *>   F-A and F-B correspond (same name, elementary in both, valid MOVEs);
      *>   F-C exists only in G1 and F-D only in G2 / G3 — neither is in a corresponding pair, so
      *>   F-D is NOT a receiving operand and keeps its VALUE.
      *>
      *> ⛔ WHY G3 EXISTS. Equivalence is a claim about the two WORDS, so the two statements have to
      *> start from identical states: G2 and G3 carry the same picture strings and the same VALUE
      *> clauses, and only the spelling of the Format-2 word differs between the two statements.
      *> A single receiver written twice would prove nothing — the second MOVE would find the work
      *> of the first already done and agree for free.
      *>
      *> EXPECTED OUTPUT, line by line, derived from GR11 + §2023:14.7.6 (each pair is a separate
      *> elementary MOVE) and never from what the compiler emits:
      *>   line 1/2  F-A: alphanumeric to alphanumeric, §2023:14.9.25.4 GR6a — equal sizes (3), so the
      *>             content transfers unchanged: XYZ. F-B: numeric to numeric, GR6d — the value 123
      *>             aligned by decimal point into PIC 9(3): 123. F-D: untouched, so still ??.
      *>             The two lines are therefore CHARACTER-IDENTICAL, which is SR11's whole content.
      *>   line 3    G2 and G3 are group items of equal length (3+3+2 = 8) holding the same
      *>             characters, so the alphanumeric comparison finds them equal: SAME=T.
      *>
      *> One golden, at 2023 only: SR11 carries no edition qualification, CORR and CORRESPONDING are
      *> reserved words in every edition this compiler targets, and no rule makes the equivalence
      *> behave differently at 85 / 2002 / 2014 — there is no per-edition branch to pin.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1MVCORR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G1.
           05 F-A PIC X(3) VALUE "XYZ".
           05 F-B PIC 9(3) VALUE 123.
           05 F-C PIC X(2) VALUE "PQ".
       01 G2.
           05 F-A PIC X(3) VALUE "abc".
           05 F-B PIC 9(3) VALUE 7.
           05 F-D PIC X(2) VALUE "??".
       01 G3.
           05 F-A PIC X(3) VALUE "abc".
           05 F-B PIC 9(3) VALUE 7.
           05 F-D PIC X(2) VALUE "??".
       01  F-B-E1 PIC ZZ9.
       01  F-B-E2 PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE CORR G1 TO G2
           MOVE CORRESPONDING G1 TO G3
           MOVE F-B OF G2 TO F-B-E1
           DISPLAY "G2=[" F-A OF G2 "|" F-B-E1 "|" F-D OF G2 "]"
           MOVE F-B OF G3 TO F-B-E2
           DISPLAY "G3=[" F-A OF G3 "|" F-B-E2 "|" F-D OF G3 "]"
           IF G2 = G3 DISPLAY "SAME=T" ELSE DISPLAY "SAME=F" END-IF
           EXIT PROGRAM.
       END PROGRAM L1MVCORR.
