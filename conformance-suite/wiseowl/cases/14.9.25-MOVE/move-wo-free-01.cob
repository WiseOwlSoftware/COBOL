*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4299-move-fault-after-a-faulted-sentence-tail
*> rules: [FMT-14.9.25.2, FMT-14.9.2.2]
*> portable: unverified
*>---
*> kb/Work PB4299 - a fault whose sentence tail holds a user-defined word not followed by a period must not cost
*> the faults after it. ISO 14.9.2.2 prints the ADD formats with operands before TO
*>   cite.py: OK  14.9.2.2  (General formats) - "identifier-2"
*> so `ADD TO W-N` is the first fault, at TO. ISO 14.4.3 makes a paragraph "a paragraph-name followed by a separator
*> period" (cite.py OK 14.4.3), so the W-N of the ADD's tail, followed by END-IF, can begin no paragraph. The next
*> sentence's MOVE omits TO, which 14.9.25.2 Format 1 prints underlined before "{ identifier-2 }" (cite.py OK
*> 14.9.25.2): the second fault, which this refusal expects. It fails if the recovery stops at the tail's W-N as a
*> paragraph header: the sentence then cannot go on, the procedure division's recovery consumes every later
*> sentence, and the MOVE's fault went unreported.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB4299TAIL.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-N PIC 9(4) VALUE 1.
PROCEDURE DIVISION.
MAIN-P.
    IF W-N = 1 THEN ADD TO W-N END-IF.
    MOVE 1 W-N.
    STOP RUN.
*>--- test
*> id: pb3666_dynamic_table_group_move
*> rules: [GR-14.6.9.2-2, GR-14.9.25.4-6]
*> accept: [2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3666 (the sibling path PB3598's review found), docs/CONFORMANCE.md D-B5: a variable-length group MOVE
*> between corresponding dynamic-capacity tables moves "Correspondingly numbered elements ... according to the rules of
*> the MOVE statement" (14.6.9.2), so the element MOVE of a PIC X sender to a PIC 1(3) USAGE BIT receiver is the
*> elementary MOVE of Table 16 (alphanumeric to boolean) and converts each character as the determination says:
*>   cite.py --check 14.6.9.2 "Correspondingly numbered elements are moved according to the rules of the MOVE statement"
*>   -> OK  14.6.9.2
*> The two elements are one byte each (8.5.1.12.3 matches tables whose elements have equal byte length), the
*> sender's elements Z, 1 and A; each converts ('1' to one, any other character to zero) and the receiver fills
*> the rest of its three positions with boolean zeros (14.6.8.6):
*>   T1 (1) = 000   T1 (2) = 100   T1 (3) = 000
*> and the operators agree: B-NOT of element 1 is 111. Before the fix element 1 displayed Z00 and element 3 A00.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3666DT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G2.
          05 T2 PIC X OCCURS DYNAMIC CAPACITY IN C2 FROM 3.
       01 G1.
          05 T1 PIC 1(3) USAGE BIT OCCURS DYNAMIC CAPACITY IN C1 FROM 1.
       01 RN PIC 1(3).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "Z" TO T2 (1)
           MOVE "1" TO T2 (2)
           MOVE "A" TO T2 (3)
           MOVE G2 TO G1
           DISPLAY "T1 " T1 (1) " " T1 (2) " " T1 (3)
           COMPUTE RN = B-NOT T1 (1)
           DISPLAY "NOT " RN
           GOBACK.
END PROGRAM PB3666DT.
*>--- test
*> id: pb3570_floating_literal_group_move_below_2002
*> rules: [GR-14.9.25.4-4]
*> portable: unverified
*>---
*> kb/Work PB3570, the negative of pb3570_floating_literal_group_move: a floating-point numeric
*> literal (ISO 8.3.3.3.3) is a COBOL-2002 introduction, so the MOVE of one to a group is
*> refused at COBOL-85 by name (COBOL0900) and accepted from 2002 on.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3570FN.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 H.
   05 H1 PIC X(6).
PROCEDURE DIVISION.
MAIN.
    MOVE 1.5E+3 TO H
    STOP RUN.
*>--- test
*> id: pb3562_boolean_literal_group_move
*> rules: [GR-14.9.25.4-4, GR-8.3.3.4.4-3]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3562, docs/CONFORMANCE.md D-B3: THE USAGE OF A BOOLEAN LITERAL.
*> A MOVE to an alphanumeric group is ISO 14.9.25.4 GR4's group move, so
*> the sender's representation, hence its usage, decides the bytes:
*>   cite.py --check 14.9.25.4 "there is no conversion of data from one form of internal representation to another"
*>   -> OK  14.9.25.4 4)  (General rules)
*> The standard states a usage for a boolean function (15.2 2) "Boolean
*> functions have an implicit usage bit") and for a national literal
*> (8.3.3.5.4 GR3 a) "usage NATIONAL") but none for a boolean literal:
*>   cite.py --check 8.3.3.4.4 "the value of a boolean literal is the value of the sequence of occurrences of boolean-character-1"
*>   -> OK  8.3.3.4.4 3)  (General rules)
*>   cite.py --check 8.3.3.4.3 "Boolean-character-1 shall be a boolean character, '0' or '1', from the computer's coded character set"
*>   -> OK  8.3.3.4.3 2)  (Syntax rules)
*> so the usage is the implementor's. WiseOwl COBOL reads the literal as
*> its characters, '0' and '1' of the coded character set: usage DISPLAY,
*> one byte a position (the one static-usage reader the compiler has,
*> IntrinsicArgumentRules.StaticUsageOf, says the same for every
*> argument screen). A boolean FUNCTION value is usage bit, so the two
*> deposit DIFFERENT bytes for the same eight boolean positions.
*> GX below is an alphanumeric group holding one PIC X(8) item.
*> EXPECTED OUTPUT (the determination, applied):
*>   L1  B"01100110" into GX: the eight characters 01100110.
*>   L2  BX"A5" into GX (8.3.3.4.4 GR5: A = 1010, 5 = 0101): 10100101.
*>   L3  MOVE FUNCTION BOOLEAN-OF-INTEGER(102 8) TO GX: usage bit, one
*>       packed byte, 102 = X"66" = "f", the group's tail space-filled:
*>       "f" and seven spaces (14.6.8 alphanumeric alignment).
*>   L4  the control: the item E8 (PIC 1(8) USAGE BIT holding the same
*>       eight positions) into GX: the same packed byte, "f" + 7 spaces.
identification division.
program-id. pb3562bl.
data division.
working-storage section.
01 gx.
   05 gxc pic x(8).
01 e8 pic 1(8) usage bit value b"01100110".
procedure division.
main-para.
    move b"01100110" to gx
    display "L1 [" gxc "]"
    move bx"A5" to gx
    display "L2 [" gxc "]"
    move function boolean-of-integer(102 8) to gx
    display "L3 [" gxc "]"
    move e8 to gx
    display "L4 [" gxc "]"
    GOBACK.
end program pb3562bl.
*>--- test
*> id: pb3666_boolean_receiver_converts_characters_below_2002
*> rules: [GR-14.9.25.4-6]
*> portable: unverified
*>---
*> kb/Work PB3666, the negative of pb3666_boolean_receiver_converts_characters: boolean data, the PICTURE symbol 1
*> and USAGE BIT, is a COBOL-2002 introduction (ISO/IEC 1989:2002), so the boolean receiver of the MOVE is refused
*> at COBOL-85 by name (COBOL0900) and accepted from 2002 on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3666NEG85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SX PIC X(2) VALUE "AB".
       01 BD PIC 1(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SX TO BD
           DISPLAY BD
           STOP RUN.
*>--- test
*> id: pb3666_dynamic_table_group_move_below_2014
*> rules: [GR-14.9.25.4-6]
*> portable: unverified
*>---
*> kb/Work PB3666, the negative of pb3666_dynamic_table_group_move: a dynamic-capacity table (OCCURS DYNAMIC) is a
*> COBOL-2014 introduction, so the program is refused at COBOL-85 and COBOL-2002 by name (COBOL0900) and accepted
*> from 2014 on.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3666DTN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G2.
          05 T2 PIC X OCCURS DYNAMIC CAPACITY IN C2 FROM 3.
       01 G1.
          05 T1 PIC 1(3) USAGE BIT OCCURS DYNAMIC CAPACITY IN C1 FROM 1.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE G2 TO G1
           STOP RUN.
*>--- test
*> id: pb426_alnum_sender_31_character_cap
*> rules: [GR-14.9.25.4-6]
*> accept: [85]
*> portable: unverified
*>---
      *> ISO §2023:14.9.25.4 GR6d 3 — THE SIZE OF AN ALPHANUMERIC SENDING OPERAND MOVING TO A NUMERIC
      *> RECEIVER, at the earliest edition WiseOwl COBOL compiles. The rule is not edition-gated: it reads
      *> identically at 85, 2002, 2014 and 2023, and the 2002 golden pb426_alnum_sender_data_incompatible
      *> carries the legs that need a 19-31 digit receiver or the >>TURN checking model (both 2002+).
      *>
      *> THE RULE, --check validated:
      *>   cite.py --check 14.9.25.4 "in which case the rightmost 31 character positions are used"
      *>     -> OK §2023:14.9.25.4 GR6 3.  "a. If the sending operand is a data item, the number of digits is
      *>        the number of character positions in the sending data item unless the number of character
      *>        positions is greater than 31, in which case the rightmost 31 character positions are used."
      *>   cite.py --check 14.9.25.4 "only the rightmost 31 characters in the literal are used"
      *>     -> OK §2023:14.9.25.4 GR6 3.  (sub-rule c, the LITERAL twin of the same window)
      *>   cite.py --check 14.6.8.2 "aligned by decimal point"
      *>     -> OK §2023:14.6.8.2 GR4  "If the receiving operand is a fixed-point numeric item, the data is
      *>        aligned by decimal point and is transferred to the receiving digits with zero fill or
      *>        truncation on either end as required."
      *>   cite.py --check 14.9.48.4 "shall be moved into the current receiving area according to the
      *>     rules for the MOVE statement" -> OK §2023:14.9.48.4 GR11c
      *>   (⚠ cite.py prints the approximate path "6) 3." for both MOVE sub-rules; the PRINTED rule numbers
      *>    are 6) d) 3) a. and 6) d) 3) c.  The CLAUSE and the TEXT are what the check establishes.)
      *>
      *> WHY EACH LEG CAN FAIL — the window is over CHARACTER POSITIONS, and it is a CAP, not a hope:
      *>   1  A40 -> PIC 9(9).  The operand is A40's rightmost 31 character positions,
      *>      "0123456789012345678901234567890" = 123456789012345678901234567890; §2023:14.6.8.2 GR4 aligns it by
      *>      decimal point into nine digit positions, truncating high-order -> 234567890. Before kb/Work
      *>      PB426 the decode consumed all FORTY positions into a signed Int128 and WRAPPED: 838277934.
      *>   2  A40 -> PIC 9(18).  The same operand, eighteen digit positions -> 345678901234567890.
      *>   3  S40 -> PIC 9(9).  S40's rightmost 31 character positions hold only the four digits "1234", so
      *>      the operand is 1234 -> 000001234.  Reading all forty positions instead would give 9876543211234
      *>      -> 543211234.  This leg is what makes the CAP itself observable at nine digit positions: it
      *>      fails for an implementation with no cap, AND for one that caps at 31 DIGIT characters rather
      *>      than 31 character positions (S40 holds only 13 digits, so a digit cap never fires) -> 543211234.
      *>   4  A35 -> PIC 9(9).  Thirty-five characters is over the cap too: the window drops the leading
      *>      four, "5678901234567890123456789012345" -> 789012345.  A31 is exactly AT the cap and is
      *>      therefore unwindowed, "1234567890123456789012345678901" -> 345678901 — the control that fails
      *>      an off-by-one window (a rightmost-30 window would answer 456789012 there).
      *>   5  A40 -> PIC ZZZZZZZZ9.  The numeric-edited receiving arm is a SECOND emit site for the same
      *>      rule (§2023:14.9.25.3 Table 16 admits alphanumeric -> numeric-edited); it carried its own uncapped
      *>      decode.  The edited image of 234567890 suppresses no zero (its high-order digit is 2).
      *>   6  S40 (1:40) -> PIC 9(9).  A reference-modified result is category alphanumeric (§2023:8.4.3.3.4
      *>      GR6), so it is an alphanumeric SENDING OPERAND and takes the same window -> 000001234.
      *>   7  UNSTRING ... INTO PIC 9(9).  §2023:14.9.48.4 GR11c transfers the examined characters "according
      *>      to the rules for the MOVE statement", so the window applies there too -> 000001234.
      *>
      *> NOTE Legs 3, 6 and 7 send content that is not all digits. At COBOL-85 no checking can be enabled
      *> (>>TURN is COBOL-2002 — negative/pb844-ec-data-incompatible-turn-below-2002), so §2023:14.9.25.4 GR6d 1
      *> sets no condition here and the deterministic decode stands; the 2002 golden measures the checked
      *> reading.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB426C85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A40 PIC X(40) VALUE "1234567890123456789012345678901234567890".
       01 A35 PIC X(35) VALUE "12345678901234567890123456789012345".
       01 A31 PIC X(31) VALUE "1234567890123456789012345678901".
       01 S40 PIC X(40) VALUE "987654321AAAAAAAAAAAAAAAAAAAAAAAAAAA1234".
       01 USRC PIC X(41) VALUE "987654321AAAAAAAAAAAAAAAAAAAAAAAAAAA1234,".
       01 R9  PIC 9(9).
       01 R18 PIC 9(18).
       01 NE  PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE A40 TO R9
           DISPLAY "1-A40-TO-9=" R9
           MOVE A40 TO R18
           DISPLAY "2-A40-TO-18=" R18
           MOVE S40 TO R9
           DISPLAY "3-S40-TO-9=" R9
           MOVE A35 TO R9
           DISPLAY "4-A35-TO-9=" R9
           MOVE A31 TO R9
           DISPLAY "4-A31-TO-9=" R9
           MOVE A40 TO NE
           DISPLAY "5-A40-TO-EDITED=" NE
           MOVE S40 (1:40) TO R9
           DISPLAY "6-REFMOD-TO-9=" R9
           MOVE ZERO TO R9
           UNSTRING USRC DELIMITED BY "," INTO R9
           DISPLAY "7-UNSTRING-TO-9=" R9
           EXIT PROGRAM.
END PROGRAM PB426C85.
*>--- test
*> id: pb3666_boolean_receiver_converts_characters
*> rules: [GR-14.9.25.4-6, GR-13.18.32.4-2]
*> accept: [2002, 2014, 2023]
*> portable: unverified
*>---
*> kb/Work PB3666, docs/CONFORMANCE.md D-B5: THE CHARACTERS A BOOLEAN ITEM RECEIVES FROM A CHARACTER SENDER.
*> Table 16 (14.9.25.3) lets an alphanumeric or a national operand be moved to a boolean receiver, and
*>   cite.py --check 14.6.8.6 "after any necessary conversion, into the corresponding boolean positions of the receiving data item"
*>   -> OK  14.6.8.6   (Receiving data items of category boolean)
*> but no rule converts a character that is not '0' or '1': a boolean character is "the value zero or one"
*>   cite.py --check 3.21 "unit of information that consists of the value zero or one"
*>   -> OK  3.21
*> and a later reference to non-boolean content is undefined (14.6.13.2 1)). The standard leaves the conversion to
*> the implementor, so WiseOwl COBOL converts EACH transferred character: '1' to boolean one, every other character
*> (a '0', a letter, a space) to boolean zero - the rule the boolean operators and ACCEPT already apply - and then
*> aligns with zero fill or truncation to the right (14.6.8.6), JUSTIFIED to the left (13.18.32). DISPLAY of the item
*> and the operators over it therefore agree for both usages. Before the fix MOVE "AB" TO a PIC 1(5) item displayed
*> AB000 while B-NOT of the same item gave 11111.
*>   cite.py --check 13.18.32.4 "the data is aligned at the rightmost character position or boolean position in the data item with zero fill for the leftmost boolean positions"
*>   -> OK  13.18.32.4 2)
*> The receivers: BD / BB are PIC 1(5) USAGE DISPLAY / USAGE BIT; DJ / BJ are the same with JUSTIFIED RIGHT.
*> EXPECTED OUTPUT (the determination, applied; each line prints BD BB DJ BJ):
*>   L1  "AB" converts to 00 and fills to 00000 everywhere; B-NOT of it is 11111 for both usages.
*>   L2  "1A0B1" converts to 10001 (full width, so JUSTIFIED aligns nothing); B-NOT BD = 01110; BD B-AND BB = 10001.
*>   L3  "101" is exact: left aligned 10100, JUSTIFIED 00101.
*>   L4  "B1" converts to 01: 01000, JUSTIFIED 00001.
*>   L5  "1 1" - the space is a character that is not '1', so boolean zero - converts to 101: 10100, JUSTIFIED 00101.
*>   L6  the national N"A1A" converts to 010 (14.9.25.4 GR6, the national character '1' is the boolean one): 01000, 00010.
*>   L7  a REFERENCE-MODIFIED receiver: "1A1" into positions 2:3 of 11111 gives 1 101 1 = 11011, for both usages
*>       (a boolean slice is a boolean item, 8.4.3.3.4 GR6).
*>   L8  STRING "1A1" into BD (11111): GR3 a) transfers the characters "in accordance with the MOVE statement rules for
*>       alphanumeric-to-alphanumeric moves" (cite.py --check 14.9.43.4 reads exactly that) and an alphanumeric move
*>       does not convert, so the conversion is D-B5's choice for undefined content, not GR3 a)'s: 101, then the two
*>       untouched positions (GR7) - 10111.
*>   L9  a GROUP sender (14.9.25.4 GR4: "an alphanumeric to alphanumeric elementary move"): the two characters 1A into the
*>       PIC 1(5) DISPLAY BD aligns them left (spaces to the right) and converts them: 10000; JUSTIFIED DJ right aligns
*>       them (spaces to the left): 00010. Into the USAGE BIT BB the same move is GR4's "no conversion of data from one
*>       form of internal representation to another", so the receiving area is the sender's BYTES fitted to the one byte
*>       BB occupies (x"31", the character '1') and its first five bits are the item: 00110 (every bit pattern is a
*>       valid boolean value, so DISPLAY and the operators agree here without a character conversion).
*>   L10 INITIALIZE ... REPLACING BOOLEAN DATA BY an alphanumeric item transfers it by the MOVE rules (14.9.20.4 GR6):
*>       "B1" converts to 01: 01000 for both usages.
*>   L11 MOVE CORRESPONDING from an alphanumeric group item CA (1Z1) to a boolean one: each corresponding pair is an
*>       elementary MOVE (14.7.6), so 1Z1 converts to 101.
*>   L12 a GROUP sender (the national group GN holding N"101") into a USAGE NATIONAL boolean item BN: GR4 treats the move
*>       as an alphanumeric to alphanumeric one with "no conversion of data from one form of internal representation to
*>       another", so the sending BYTES (UTF-16BE pairs) fill the receiving area and BN holds the national characters
*>       101, not the characters the bytes would convert to if they were read as 8-bit characters: BN is 101 and
*>       B-NOT BN is 010. The conversion applies to characters only, never to that byte image (review R1-1).
*>   L13 kb/Work PB3697: a GROUP sender GA4 holding the alphanumeric "A1Z1" into the USAGE NATIONAL boolean item BQ
*>       (PIC 1(4)). GR4 fills BQ's storage with the sending BYTES, unconverted (x41 x31 x5A x31 and four spaces fit its
*>       eight bytes); BQ's characters are those bytes read as UTF-16BE pairs (x4131 x5A31 x2020 x2020), none of which is
*>       the national '1', so D-B5 converts each to boolean zero: BQ is 0000 and B-NOT BQ is 1111. Left unconverted
*>       the four CJK characters would sit in the item, and DISPLAY, a comparison and the operators would disagree.
*>   L14 a READ of the eight characters A1Z1B101 into an ELEMENTARY boolean record area RB (PIC 1(8)): 14.9.30.4 GR13 c)
*>       makes the record "available in the record area", the same storage-area store as the group move, so the
*>       characters convert: A 1 Z 1 B 1 0 1 give 01010101 and B-NOT RB is 10101010. A second READ finds the file at
*>       its end, so the AT END phrase runs and no store is made.
*>   L15 the same record READ into the USAGE NATIONAL boolean record RQ (PIC 1(4), eight bytes): its four pairs are
*>       x4131 x5A31 x4231 x3031, none the national '1', so RQ is 0000 and B-NOT RQ is 1111.
*>   L16 the same record READ into a file with TWO record descriptions, MA PIC X(4) and MB PIC 1(8): 13.18.33.4 GR3
*>       (cite.py --check 13.18.33.4 "Multiple level 1 entries subordinate to a FD or SD entry represent implicit
*>       redefinitions of the same area" -> OK 3)) makes MA a description of the same area the record fills, so the
*>       record's characters are MA's and the READ must not rewrite them to boolean positions: MA reads A1Z1 (the
*>       first four characters of A1Z1B101). A boolean MB holding the other characters is the undefined content of
*>       14.6.13.2 1), reached through another description of its storage (review R1-1).
*>   L17 the same through a SAME RECORD AREA clause (cite.py --check 12.4.6.4.4 "This is equivalent to an implicit
*>       redefinition of the area with records aligned on the leftmost byte position" -> OK 2)): READ FS2 (record
*>       SB PIC 1(8)) makes the record available in the area FS1's record SA PIC X(4) describes too, so SA reads A1Z1.
*>   L18 the same record READ into an EXTERNAL file FX whose one record RX is PIC 1(8), then a CALLed program that
*>       describes the same file and record as external with the redefinition RA2 PIC X(8) (13.18.22.4 GR4 b) -> data
*>       "may be accessed by any runtime element in the run unit that describes the same file and records as external";
*>       GR6 lets the second element add its own complete redefinition of the record). The area is one cell for the run
*>       unit, so RA2 reads the record the READ made available, A1Z1B101, and the READ must not rewrite it to the
*>       boolean positions RX alone would show. L14's file is not external and has no other description, so it converts.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3666CC.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FA ASSIGN TO "PB3666L14.DAT".
           SELECT FB ASSIGN TO "PB3666L14.DAT".
           SELECT FQ ASSIGN TO "PB3666L14.DAT".
           SELECT FM ASSIGN TO "PB3666L14.DAT".
           SELECT FS1 ASSIGN TO "PB3666L14.DAT".
           SELECT FS2 ASSIGN TO "PB3666L14.DAT".
           SELECT FX ASSIGN TO "PB3666L14.DAT".
       I-O-CONTROL.
           SAME RECORD AREA FOR FS1 FS2.
       DATA DIVISION.
       FILE SECTION.
       FD FA.
       01 RA PIC X(8).
       FD FB.
       01 RB PIC 1(8).
       FD FQ.
       01 RQ PIC 1(4) USAGE NATIONAL.
       FD FM.
       01 MA PIC X(4).
       01 MB PIC 1(8).
       FD FS1.
       01 SA PIC X(4).
       FD FS2.
       01 SB PIC 1(8).
       FD FX IS EXTERNAL.
       01 RX PIC 1(8).
       WORKING-STORAGE SECTION.
       01 SX-AB  PIC X(2) VALUE "AB".
       01 SX-MIX PIC X(5) VALUE "1A0B1".
       01 SX-3   PIC X(3) VALUE "101".
       01 SX-B1  PIC X(2) VALUE "B1".
       01 SX-SP  PIC X(3) VALUE "1 1".
       01 SN-3   PIC N(3) VALUE N"A1A".
       01 GA.
          05 GA1 PIC X VALUE "1".
          05 GA2 PIC X VALUE "A".
       01 GC.
          05 CA PIC X(3) VALUE "1Z1".
       01 GT.
          05 CA PIC 1(3).
       01 GN.
          05 GN1 PIC N(3) VALUE N"101".
       01 BN PIC 1(3) USAGE NATIONAL.
       01 GA4.
          05 GA4-1 PIC X(4) VALUE "A1Z1".
       01 BQ PIC 1(4) USAGE NATIONAL.
       01 RB8 PIC 1(8).
       01 RQ4 PIC 1(4) USAGE NATIONAL.
       01 RV PIC 1(3) USAGE NATIONAL.
       01 BD PIC 1(5).
       01 BB PIC 1(5) USAGE BIT.
       01 DJ PIC 1(5) JUSTIFIED RIGHT.
       01 BJ PIC 1(5) USAGE BIT JUSTIFIED RIGHT.
       01 RN PIC 1(5).
       01 RM PIC 1(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SX-AB TO BD BB DJ BJ
           DISPLAY "L1 " BD " " BB " " DJ " " BJ
           COMPUTE RN = B-NOT BD
           COMPUTE RM = B-NOT BB
           DISPLAY "L1 not " RN " " RM
           MOVE SX-MIX TO BD BB DJ BJ
           DISPLAY "L2 " BD " " BB " " DJ " " BJ
           COMPUTE RN = B-NOT BD
           COMPUTE RM = BD B-AND BB
           DISPLAY "L2 not " RN " and " RM
           MOVE SX-3 TO BD BB DJ BJ
           DISPLAY "L3 " BD " " BB " " DJ " " BJ
           MOVE SX-B1 TO BD BB DJ BJ
           DISPLAY "L4 " BD " " BB " " DJ " " BJ
           MOVE SX-SP TO BD BB DJ BJ
           DISPLAY "L5 " BD " " BB " " DJ " " BJ
           MOVE SN-3 TO BD BB DJ BJ
           DISPLAY "L6 " BD " " BB " " DJ " " BJ
           MOVE B"11111" TO BD BB
           MOVE "1A1" TO BD (2:3)
           MOVE "1A1" TO BB (2:3)
           DISPLAY "L7 " BD " " BB
           MOVE B"11111" TO BD
           STRING "1A1" DELIMITED BY SIZE INTO BD
           DISPLAY "L8 " BD
           MOVE GA TO BD
           MOVE GA TO DJ
           MOVE GA TO BB
           DISPLAY "L9 " BD " " DJ " " BB
           INITIALIZE BD BB REPLACING BOOLEAN DATA BY SX-B1
           DISPLAY "L10 " BD " " BB
           MOVE CORRESPONDING GC TO GT
           DISPLAY "L11 " CA OF GT
           MOVE GN TO BN
           COMPUTE RV = B-NOT BN
           DISPLAY "L12 " BN " not " RV
           MOVE GA4 TO BQ
           COMPUTE RQ4 = B-NOT BQ
           DISPLAY "L13 " BQ " not " RQ4
           OPEN OUTPUT FA
           MOVE "A1Z1B101" TO RA
           WRITE RA
           CLOSE FA
           OPEN INPUT FB
           READ FB
           DISPLAY "L14 " RB
           COMPUTE RB8 = B-NOT RB
           DISPLAY "L14 not " RB8
           READ FB AT END DISPLAY "L14 at end"
           CLOSE FB
           OPEN INPUT FQ
           READ FQ
           DISPLAY "L15 " RQ
           COMPUTE RQ4 = B-NOT RQ
           DISPLAY "L15 not " RQ4
           CLOSE FQ
           OPEN INPUT FM
           READ FM
           DISPLAY "L16 " MA
           CLOSE FM
           OPEN INPUT FS1 FS2
           READ FS2
           DISPLAY "L17 " SA
           CLOSE FS1 FS2
           OPEN INPUT FX
           READ FX
           CALL "PB3666XB"
           CLOSE FX
           GOBACK.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3666XB.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FX ASSIGN TO "PB3666L14.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD FX IS EXTERNAL.
       01 RX2 PIC 1(8).
       01 RA2 PIC X(8).
       PROCEDURE DIVISION.
           DISPLAY "L18 " RA2
           GOBACK.
       END PROGRAM PB3666XB.
       END PROGRAM PB3666CC.
