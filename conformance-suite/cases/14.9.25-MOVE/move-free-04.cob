*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3598_odo_bit_run_tail_variable_group
*> rules: [GR-14.9.25.4-9]
*> accept: [2014, 2023]
*> portable: unverified
*>---
      *> kb/Work PB3598 - THE IMPLICIT FILLER AFTER AN OCCURS DEPENDING BIT RUN TRAVELS IN A VARIABLE-LENGTH GROUP MOVE AT A COUNT
      *> BELOW THE MAXIMUM.  Each group holds a dynamic-length item, so it is a variable-length group (8.5.1.12.1) and ISO 14.9.25.4
      *> GR9 a) governs the move: "The content of each character position that is not occupied by a corresponding table is moved to
      *> the corresponding character position in the receiving group".  No table here is a corresponding table (8.5.1.12.2: "Two
      *> tables correspond if at least one of them is a dynamic-capacity table"; these are OCCURS DEPENDING tables), so GR9 a) moves
      *> every character position, the filler included.  The count NS / NR is a data item OUTSIDE the groups, so 13.18.38.4 GR8 a)
      *> applies: "only that part of the table area that is specified by the value of the data item referenced by data-name-1 at the
      *> start of the operation will be used", and 13.18.38.4 7) says "The content of a data item whose occurrence number exceeds
      *> the value of the data item referenced by data-name-1 is undefined".  So the bits of an occurrence past the count are
      *> IMPLEMENTOR LATITUDE, and the standard does not decide them: this implementation keeps the receiver's (as it has since
      *> kb/Work PB3030), where the fixed-length lane (pb3598_odo_bit_run_tail_travels_with_the_group) moves whole characters.  The
      *> expected values below spell that choice for T(4) (V1, V4) and T(2) (V3), and they are not the standard's; only the
      *> filler bits are bound by the rule above.
      *>
      *> The group is B PIC 1(2) and T PIC 1(3) OCCURS 1 TO 4: its maximum extent is 2 + 12 = 14 bits, two characters, and the two
      *> bits past T(4) are 8.5.1.6.3's implicit filler ("as needed to increase the number of bits to fill an integral number of
      *> characters"), which no occurrence owns, so no count makes them an unused occurrence's: at a count whose last character
      *> reaches them they are moved with that character.  The receiving store used to keep the receiver's bits from the first
      *> unused occurrence to the END of the member, so it dropped them.
      *>
      *> DERIVATION.  The sender S holds B = 01, T(1..4) = 101 010 011 111 and the filler 10 (INITIALIZE ... WITH FILLER, then each
      *> item): at count 3 its two characters are 01 101 010 = 0x6A "j" and 011 111 10 = 0x7E "~".  The receiver R holds zeros but
      *> T(3) = 011: its second character is 011 000 00 = 0x60 "`".  Every case sets the receiver's count and reads R at count 3.
      *>   V1  NR = 3: B, T(1..3) come from S, T(4) stays R's (000), the filler is S's (10): "j" then 011 000 10 = 0x62 "b".  [ajb]
      *>   V2  NR = 2: the extent is 8 bits, one character, all used: "j"; the second character is R's own, "`".          [aj`]
      *>   V3  NR = 1: the extent is 5 bits; T(2) starts at bit 5 inside the first character and keeps R's bits (000): 01101 000
      *>       = 0x68 "h"; the second character is R's own.                                                                [ah`]
      *>   V4  the same as V1 into a CELL-BACKED group (ADDRESS OF taken), which stores through the same splice.            [ajb]
      *> The leading "a" is the dynamic-length item, moved whole.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3598VLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS PIC 9.
       01 NR PIC 9.
       01 NC PIC 9.
       01 S.
          05 DS PIC X DYNAMIC LENGTH LIMIT 5.
          05 BS PIC 1(2) USAGE BIT.
          05 TS PIC 1(3) USAGE BIT OCCURS 1 TO 4 DEPENDING ON NS.
       01 R.
          05 DR PIC X DYNAMIC LENGTH LIMIT 5.
          05 BR PIC 1(2) USAGE BIT.
          05 TR PIC 1(3) USAGE BIT OCCURS 1 TO 4 DEPENDING ON NR.
       01 GC.
          05 DC PIC X DYNAMIC LENGTH LIMIT 5.
          05 BC PIC 1(2) USAGE BIT.
          05 TC PIC 1(3) USAGE BIT OCCURS 1 TO 4 DEPENDING ON NC.
       01 P USAGE POINTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET P TO ADDRESS OF GC
           MOVE 4 TO NS
           MOVE "a" TO DS
           INITIALIZE S WITH FILLER REPLACING BOOLEAN DATA BY B"10"
           MOVE B"01" TO BS
           MOVE B"101" TO TS (1)
           MOVE B"010" TO TS (2)
           MOVE B"011" TO TS (3)
           MOVE B"111" TO TS (4)
           MOVE 3 TO NS
           PERFORM RESET-R
           MOVE 3 TO NR
           MOVE S TO R
           DISPLAY "V1 [" R "]"
           PERFORM RESET-R
           MOVE 2 TO NR
           MOVE S TO R
           MOVE 3 TO NR
           DISPLAY "V2 [" R "]"
           PERFORM RESET-R
           MOVE 1 TO NR
           MOVE S TO R
           MOVE 3 TO NR
           DISPLAY "V3 [" R "]"
           MOVE 4 TO NC
           MOVE "b" TO DC
           INITIALIZE GC WITH FILLER REPLACING BOOLEAN DATA BY B"00"
           MOVE B"00" TO BC
           MOVE B"000" TO TC (1) TC (2) TC (4)
           MOVE B"011" TO TC (3)
           MOVE 3 TO NC
           MOVE S TO GC
           DISPLAY "V4 [" GC "]"
           GOBACK.
       RESET-R.
           MOVE 4 TO NR
           MOVE "b" TO DR
           INITIALIZE R WITH FILLER REPLACING BOOLEAN DATA BY B"00"
           MOVE B"00" TO BR
           MOVE B"000" TO TR (1) TR (2) TR (4)
           MOVE B"011" TO TR (3).
END PROGRAM PB3598VLG.
*>--- test
*> id: message-tag-refused-move-receiver
*> rules: [SR-14.9.25.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 14.9.25.3 SR1: "The class of identifier-1 or identifier-2 shall not be index, message-tag, object, or
      *> pointer." (cite.py --check 14.9.25.3 OK, SR 1.)
      *> A message tag is the RECEIVING item of this MOVE: the sending and receiving arms must agree
      *> (feedback_two_arm_dispatch). Without the screen the statement compiled and stored nothing.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDMOVERECEIVER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N TO T
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDMOVERECEIVER.
*>--- test
*> id: message-tag-refused-move-sender
*> rules: [SR-14.9.25.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 14.9.25.3 SR1: "The class of identifier-1 or identifier-2 shall not be index, message-tag, object, or
      *> pointer." (cite.py --check 14.9.25.3 OK, SR 1.)
      *> A message tag is the SENDING item of this MOVE.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDMOVESENDER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE T TO N
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDMOVESENDER.
*>--- test
*> id: pb423_move_operand_class_admitted
*> rules: [SR-14.9.25.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB423. ISO 1989:2023 14.9.25.3 SR1 - "The class of identifier-1 or identifier-2 shall not be
      *> index, message-tag, object, or pointer" - is a prohibition, so its POSITIVE witness is that the screen
      *> rejects the classes the rule NAMES and nothing else. This program declares the very items whose classes
      *> SR1 bars and then references them only where the standard admits them, so every statement is legal and
      *> the widened screen must stay silent on all of them.
      *>
      *>   - SET P TO ADDRESS OF X        - 13.18.60.3 SR9 lists a SET statement among the references a
      *>                                    data-pointer data item may appear in; MOVE is not on that list.
      *>   - SET Q TO P                   - the same rule, pointer to pointer.
      *>   - MOVE X TO Y                  - two category-alphanumeric items: class alphanumeric on both sides
      *>                                    (8.5.2.1 Table 2), which SR1 does not reach at all.
      *>
      *> EXPECTED VALUES, COMPUTED FROM THE RULES (never measured):
      *>   Y  - 14.9.25.4 GR4 copies X's five characters into Y's five: HELLO.
      *>   EQ - 8.8.4.2.16 (Comparison of pointer operands): "The operands are equal if they reference the same
      *>        address." Q was SET from P, so both reference X's address and the relation is true: SAME.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB423CLASSOK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(5) VALUE "HELLO".
       01 Y PIC X(5) VALUE SPACES.
       01 P USAGE POINTER.
       01 Q USAGE POINTER.
       PROCEDURE DIVISION.
           SET P TO ADDRESS OF X
           SET Q TO P
           MOVE X TO Y
           DISPLAY "Y=[" Y "]"
           IF Q = P
               DISPLAY "EQ=SAME"
           ELSE
               DISPLAY "EQ=DIFF"
           END-IF
           GOBACK.
END PROGRAM PB423CLASSOK.
*>--- test
*> id: pb124-move-index-function
*> rules: [SR-14.9.25.3-1, GR-15.2-6]
*> portable: unverified
*>---
      *> ISO 15.2 item 6: "Index functions. These are of the class and category index." MAX over index
      *> arguments is one (15.59.1's Index row), and 14.9.25.3 SR1 bars class index from MOVE - the result's
      *> STORAGE category (numeric) made it indistinguishable from a numeric sender before, so the move
      *> silently stored an occurrence-number image (kb/Work PB124 wave 5b, GR-15.2-6).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB124NG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 IX1 USAGE INDEX.
       01 IX2 USAGE INDEX.
       01 R PIC 9(9).
       01 RS PIC X(8).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION MAX(IX1 IX2) TO RS
           STOP RUN.
*>--- test
*> id: pb73-move-alphabetic-view-to-numeric
*> rules: [SR-14.9.25.3-10]
*> portable: unverified
*>---
      *> ISO 8.4.3.3.4 GR6 + 14.9.25.3 Table 16: an ALPHABETIC item's slice is alphabetic, and Alphabetic -> Numeric
      *> is "No" (as for the unsliced item). kb/Work PB73 (2026-08-18); --permissive warns and admits (GnuCOBOL's
      *> any-slice-is-alphanumeric reading).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB73AVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A  PIC A(4)  VALUE "ABCD".
       01 N9    PIC 9(2).
       PROCEDURE DIVISION.
           MOVE WS-A(1:2) TO N9.
           STOP RUN.
*>--- test
*> id: pb6377-move-folded-numeric-function-to-alphanumeric
*> rules: [SR-14.9.25.3-10, GR-15.2-4]
*> portable: unverified
*>---
      *> kb/Work PB6377. ISO 15.43.1: "The type of this function depends upon the argument types as follows" - an
      *> Alphanumeric argument (E, numeric-edited, is of class alphanumeric) makes HIGHEST-ALGEBRAIC a NUMERIC
      *> function (cite.py OK). "Numeric functions. These are of the class and category numeric" (15.2 GR4), the
      *> Noninteger row of 14.9.25.3 SR10 Table 16 whatever a particular reference's value (kb/Work PB73), which shall
      *> not move to an alphanumeric receiver. Its value here, 999, is known at compile time and has no decimal point,
      *> but the row is the function's type: the MOVE is refused (COBOL0819) exactly as MOVE FUNCTION SQRT (4) TO X is.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6377N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 E PIC ZZ9.
       77 X PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (E) TO X
           STOP RUN.
*>--- test
*> id: pb73-move-numeric-function-to-alphanumeric
*> rules: [SR-14.9.25.3-10, GR-15.2-4]
*> portable: unverified
*>---
      *> ISO 14.9.25.3 SR10 / Table 16: a Noninteger numeric sender shall not be moved to an alphanumeric receiver.
      *> A NUMERIC function (15.2 item 4) is the Noninteger row - 8.4.3.2.3 SR11's principle ("a numeric function shall
      *> not be specified where an integer operand is required, even though a particular reference ... might yield
      *> an integer value"). kb/Work PB73: admitted before the adjudication; --permissive keeps the admission with a
      *> warning (the item-92 text form).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB73NFX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X10 PIC X(10).
       PROCEDURE DIVISION.
           MOVE FUNCTION SQRT(2) TO X10.
           STOP RUN.
*>--- test
*> id: pb73-move-numval-function-to-national
*> rules: [SR-14.9.25.3-10, GR-15.2-4]
*> portable: unverified
*>---
      *> ISO 14.9.25.3 Table 16: Noninteger numeric -> National is "No"; NUMVAL is a NUMERIC function (15.67.1), so
      *> its temporary is the Noninteger row whatever the argument's value (8.4.3.2.3 SR11). kb/Work PB73.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB73NVN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N10 PIC N(10).
       PROCEDURE DIVISION.
           MOVE FUNCTION NUMVAL("12") TO N10.
           STOP RUN.
*>--- test
*> id: pb6377_move_folded_integer_function_to_alphanumeric
*> rules: [SR-14.9.25.3-10, GR-15.2-5]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB6377. ISO 15.43.1: "The type of this function depends upon the argument types as follows" - an
      *> Integer argument makes HIGHEST-ALGEBRAIC an INTEGER function (cite.py OK). An integer function has "no digits
      *> to the right of the decimal point" (15.2 GR5), so it is the Integer row of 14.9.25.3 SR10 Table 16, which moves
      *> to an alphanumeric receiver. HIGHEST-ALGEBRAIC of PIC 999 is 999 (15.43.4 RV2), the value the compiler knows
      *> at compile time; moved to PIC X(3) it is "999".
      *> Fails if the folded value and the unfolded call take different Table 16 rows (the row is the function's
      *> type, never the form of its value), here by refusing the integer function.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6377I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       77 I PIC 999.
       77 X PIC X(3).
       PROCEDURE DIVISION.
           MOVE FUNCTION HIGHEST-ALGEBRAIC (I) TO X
           DISPLAY X
           GOBACK.
END PROGRAM PB6377I.
*>--- test
*> id: pb390-move-corr-elementary-operand
*> rules: [SR-14.9.25.3-12]
*> portable: unverified
*>---
*> kb/Work PB390 - ISO 14.9.25.3 SR12's FIRST half, at MOVE: "Identifier-3 and identifier-4 shall specify
*> group data items and shall not be reference-modified." ELEM is elementary. The half was already decided
*> at bind (kb/Work PB236 moved the CORRESPONDING group screen there) but only the ADD spelling had a
*> negative case - `grep -rln "MOVE CORR" tests/conformance/negative/` returned nothing - so SR12's row was
*> being asked to close on a test of 14.9.2.3 SR6. This is the MOVE case, and it sits beside
*> pb390-move-corr-reference-modified, which is the same sentence's second half.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB390CORRELEM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 ELEM PIC X(3) VALUE "ABC".
01 GRP.
   05 A PIC X(3) VALUE SPACES.
PROCEDURE DIVISION.
MAIN.
    MOVE CORRESPONDING ELEM TO GRP.
    STOP RUN.
*>--- test
*> id: pb390-move-corr-reference-modified
*> rules: [SR-14.9.25.3-12]
*> portable: unverified
*>---
*> kb/Work PB390 - ISO 14.9.25.3 SR12's SECOND half: "Identifier-3 and identifier-4 shall specify group
*> data items AND SHALL NOT BE REFERENCE-MODIFIED." Only the first half was ever checked. The second was
*> assumed away by a code comment claiming a group "cannot" be reference-modified - false: a group item is
*> reference-modifiable and has its own golden (conformance-suite/cases/8.4.3.3-Reference-modification/pb70_group_reference_modification).
*> 8.4.3.3.4 GR6 makes the result "an elementary data item", which is why the arithmetic spellings
*> (14.9.2.3 SR6 / 14.9.44.3 SR6, whose operands shall be group items) refuse it too.
*> Measured before the fix: this program COMPILED and RAN, moving the WHOLE group with the reference
*> modifier silently discarded - a wrong answer, not a loud one.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB390CORRRM.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G1.
   05 A PIC X(3) VALUE "ABC".
   05 B PIC X(3) VALUE "DEF".
01 G2.
   05 A PIC X(3) VALUE SPACES.
   05 B PIC X(3) VALUE SPACES.
PROCEDURE DIVISION.
MAIN.
    MOVE CORRESPONDING G1(1:3) TO G2.
    STOP RUN.
