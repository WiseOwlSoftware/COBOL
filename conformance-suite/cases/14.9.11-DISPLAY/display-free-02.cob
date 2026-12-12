*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3441_vlg_display_national_members
*> rules: [GR-14.9.11.4-7, DOC-A.1-57, DOC-A.1-63]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB3441 - DISPLAY, FUNCTION LENGTH, FUNCTION BYTE-LENGTH, MOVE and comparison of a VARIABLE-LENGTH GROUP
      *> that holds a DYNAMIC-LENGTH NATIONAL item and a DYNAMIC-CAPACITY TABLE of national elements.
      *>
      *> ISO 1989:2023 14.9.11.4 GR7: "If identifier-1 references a variable-length group, the format in which its
      *> contents are displayed is defined by the implementor." DOC-A.1-57 is that determination: the members' images
      *> in declaration order, each dynamic member at its CURRENT extent, and the image of a group IS its storage, so a
      *> NATIONAL member - fixed or dynamic-length alike - contributes the bytes it occupies: two a character position,
      *> UTF-16BE, high-order byte first (13.18.60.4 GR8 leaves the size to the implementor; D-N1 pins two). 15.50.4
      *> rule 7 makes FUNCTION LENGTH of the group the sum of its members' extents, so the displayed width, LENGTH and
      *> BYTE-LENGTH are one number. Before the fix a dynamic national leaf and a national table element were
      *> displayed ONE character a position, so DISPLAY showed a width LENGTH did not count, and a MOVE of such a
      *> group into another stored the character image as though it were the table's byte image (a corrupted table).
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE DETERMINATION - NOT FROM A RUN. The national literals are hexadecimal so
      *> that each position's two bytes are printable ASCII: NX"4142" is ONE position, U+4142, whose bytes are 41 42,
      *> "AB". Each table element is N(2), four bytes.
      *>   G1  GD "ABCD" (2 positions, 4 bytes) + GT(1) "EFGH" + GT(2) "IJKL" + GN "06"        4 + 8 + 2 = 14
      *>   G2  GD shortened to one position "MN" (the table and GN are unchanged)               2 + 8 + 2 = 12
      *>   H   MOVE G TO H gives H the same members at the same extents (14.9.25.4 GR9; 14.6.9.2)   12
      *>   Q   QH "h" + QA "AB" + QB "7" + QT(1) "CD" "x" + QT(2) "EFGH" "y" - the nested group and a FIXED table
      *>       of variable-length elements, each occurrence its own national item                 1 + 2 + 1 + 3 + 5 = 12
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3441A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 GD PIC N DYNAMIC LENGTH LIMIT IS 10.
          05 GT PIC N(2) OCCURS DYNAMIC CAPACITY IN GC FROM 1.
          05 GN PIC 9(2).
       01 H.
          05 HD PIC N DYNAMIC LENGTH LIMIT IS 10.
          05 HT PIC N(2) OCCURS DYNAMIC CAPACITY IN HC FROM 1.
          05 HN PIC 9(2).
       01 Q.
          05 QH PIC X VALUE "h".
          05 QI.
             10 QA PIC N DYNAMIC LENGTH LIMIT IS 6.
             10 QB PIC 9.
          05 QT OCCURS 2.
             10 QN PIC N DYNAMIC LENGTH LIMIT IS 4.
             10 QX PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE NX"41424344" TO GD
           MOVE NX"45464748" TO GT(1)
           MOVE NX"494A4B4C" TO GT(2)
           MOVE 6 TO GN
           DISPLAY "G1=[" G "] " FUNCTION LENGTH (G) " " FUNCTION BYTE-LENGTH (G)
           MOVE NX"4D4E" TO GD
           DISPLAY "G2=[" G "] " FUNCTION LENGTH (G) " " FUNCTION BYTE-LENGTH (G)
           MOVE G TO H
           DISPLAY "H=[" H "] " FUNCTION LENGTH (H) " " FUNCTION BYTE-LENGTH (H)
           IF G = H DISPLAY "EQ" ELSE DISPLAY "NE" END-IF
           IF HD = NX"4D4E" DISPLAY "HD-OK" ELSE DISPLAY "HD-BAD" END-IF
           IF HT (2) = NX"494A4B4C" DISPLAY "HT2-OK" ELSE DISPLAY "HT2-BAD" END-IF
           MOVE NX"4142" TO QA
           MOVE 7 TO QB
           MOVE NX"4344" TO QN (1)
           MOVE "x" TO QX (1)
           MOVE NX"45464748" TO QN (2)
           MOVE "y" TO QX (2)
           DISPLAY "Q=[" Q "] " FUNCTION LENGTH (Q) " " FUNCTION BYTE-LENGTH (Q)
           GOBACK.
       END PROGRAM PB3441A.
*>--- test
*> id: pb3441_vlg_display_national_members_cell
*> rules: [GR-14.9.11.4-7, DOC-A.1-57, DOC-A.1-63]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB3441 - the CELL-BACKED twin of pb3441_vlg_display_national_members: an EXTERNAL record holding a
      *> DYNAMIC-LENGTH NATIONAL item and a DYNAMIC-CAPACITY TABLE of national elements composes the same image a declared
      *> group does - the national member is the two bytes a position it occupies (DOC-A.1-57, DOC-A.1-63; 13.18.60.4 GR8,
      *> D-N1), so DISPLAY, LENGTH and BYTE-LENGTH agree (15.50.4 rule 7) - and moves, element by element, to and from a
      *> declared group of the same shape and to another cell (14.9.25.4 GR9; 14.6.9.2).
      *>
      *> The SHORTER sender's MOVE reaches the receiver's table through 14.9.25.4 GR9b: a dynamic-capacity table that lies
      *> beyond the sender's last character is in the excess part, and 14.6.9.4 says of it "the current capacity of the
      *> dynamic table is unaffected, and each element of the dynamic table is space-filled". The elements of a NATIONAL
      *> table are filled with the national space (the UTF-16BE pair 00 20, ISO 13.18.60.4 GR8 and D-N1), which is what
      *> comparison with SPACES asks - the byte 0x20 twice would be U+2020, not a space.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE DETERMINATION - NOT FROM A RUN (the national literals are hexadecimal so each
      *> position's two bytes are printable ASCII: NX"4142" is ONE position, "AB"; every table element is N(2), 4 bytes):
      *>   X1  XF "a" + XD "ABCD" + XT(1) "EFGH" + XT(2) "IJKL"                                  1 + 4 + 8 = 13
      *>   X2  XD shortened to one position "MN"                                                 1 + 2 + 8 = 11
      *>   Y   MOVE PB3441XE TO PB3441YE: the same members at the same extents                   11
      *>   D   MOVE PB3441YE TO D (a declared group of the same shape)                           11, its table 2 elements
      *>   Z   MOVE SG TO PB3441YE (SG = "b" + S2 "QR", no table): the table keeps its capacity 2 and each element is
      *>       the national space; 1 + 2 + 2 x 4 = 11
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3441B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB3441XE EXTERNAL.
          05 XF PIC X.
          05 XD PIC N DYNAMIC LENGTH LIMIT IS 5.
          05 XT PIC N(2) OCCURS DYNAMIC CAPACITY IN XC FROM 2.
       01 PB3441YE EXTERNAL.
          05 YF PIC X.
          05 YD PIC N DYNAMIC LENGTH LIMIT IS 5.
          05 YT PIC N(2) OCCURS DYNAMIC CAPACITY IN YC FROM 2.
       01 D.
          05 DF PIC X.
          05 DD PIC N DYNAMIC LENGTH LIMIT IS 5.
          05 DT PIC N(2) OCCURS DYNAMIC CAPACITY IN DC FROM 2.
       01 SG.
          05 S1 PIC X.
          05 S2 PIC N DYNAMIC LENGTH LIMIT IS 5.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "a" TO XF
           MOVE NX"41424344" TO XD
           MOVE NX"45464748" TO XT (1)
           MOVE NX"494A4B4C" TO XT (2)
           DISPLAY "X1=[" PB3441XE "] " FUNCTION LENGTH (PB3441XE) " " FUNCTION BYTE-LENGTH (PB3441XE)
           MOVE NX"4D4E" TO XD
           DISPLAY "X2=[" PB3441XE "] " FUNCTION LENGTH (PB3441XE) " " FUNCTION BYTE-LENGTH (PB3441XE)
           MOVE PB3441XE TO PB3441YE
           DISPLAY "Y=[" PB3441YE "] " FUNCTION LENGTH (PB3441YE) " " FUNCTION BYTE-LENGTH (PB3441YE)
           IF YD = NX"4D4E" DISPLAY "YD-OK" ELSE DISPLAY "YD-BAD" END-IF
           IF YT (2) = NX"494A4B4C" DISPLAY "YT2-OK" ELSE DISPLAY "YT2-BAD" END-IF
           MOVE PB3441YE TO D
           DISPLAY "D=[" D "] " FUNCTION LENGTH (D) " " FUNCTION BYTE-LENGTH (D)
           IF DT (1) = NX"45464748" DISPLAY "DT1-OK" ELSE DISPLAY "DT1-BAD" END-IF
           MOVE "b" TO S1
           MOVE NX"5152" TO S2
           MOVE SG TO PB3441YE
           DISPLAY "Z " FUNCTION LENGTH (PB3441YE) " " FUNCTION BYTE-LENGTH (PB3441YE)
           IF YD = NX"5152" DISPLAY "YD-OK" ELSE DISPLAY "YD-BAD" END-IF
           IF YT (1) = SPACES AND YT (2) = SPACES DISPLAY "YT-SPACES" ELSE DISPLAY "YT-NOT-SPACES" END-IF
           GOBACK.
       END PROGRAM PB3441B.
*>--- test
*> id: l1-display-object-reference-operand
*> rules: [SR-14.9.11.3-1]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.3 SR1 — "Identifier-1 shall not reference a data item of class message-tag, object,
      *> or pointer."
      *> (cite.py --check 14.9.11.3 "Identifier-1 shall not reference a data item of class message-tag,
      *> object, or pointer." -> OK, §2023:14.9.11.3 rule 1.)
      *>
      *> DERIVED BEFORE MEASURING. §2023:8.5.2.1 Table 2 puts category object-reference in CLASS OBJECT, the
      *> second of the three classes SR1 names, so a USAGE OBJECT REFERENCE item is not a legal
      *> identifier-1 and this program shall be REJECTED at 2002+ (usage-object-reference-2002).
      *> Before kb/Work PB148 it compiled clean and printed the CLR object's ToString().
      *>
      *> THE THIRD CLASS SR1 NAMES IS VACUOUS HERE AND IS NOT COUNTED AS PASSING: class message-tag belongs
      *> to the message control system, which this compiler does not model at all (there is no Usage member
      *> to construct one from — IntrinsicArgumentRules states the deliberate absence), so no message-tag
      *> operand can be written. That arm is satisfied by ABSENCE, not by a check, and is recorded as such
      *> on the inventory row rather than claimed as tested.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPOBJ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-OB USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY WS-OB
           STOP RUN.
*>--- test
*> id: l1_display_admitted_classes
*> rules: [SR-14.9.11.3-1]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.3 SR1 — "Identifier-1 shall not reference a data item of class message-tag, object,
      *> or pointer." (cite.py --check 14.9.11.3 "Identifier-1 shall not reference a data item of class
      *> message-tag, object, or pointer." -> OK, §2023:14.9.11.3 rule 1.)
      *>
      *> THE ADMIT SIDE OF A CLOSED EXCLUSION LIST. SR1 names THREE classes and no others, so every other
      *> §2023:8.5.2.1 Table 2 class is a legal identifier-1 and §2023:14.9.11.4 GR1 transfers its content to the
      *> device. This golden exists so that the operand-CLASS gate kb/Work PB148 installed (and any later
      *> widening of it) cannot quietly over-reject: the three negatives
      *> conformance:negative/l1-display-{pointer,program-pointer,object-reference}-operand are green when
      *> the screen rejects too MUCH as well as when it rejects exactly right, and only this file tells
      *> them apart.
      *>
      *> DERIVED EXPECTATIONS, each from Table 2 plus §2023:14.9.11.4 GR1 ("the content of each operand …
      *> transferred to the device in the order listed"):
      *>   ALNUM=HELLO   — PIC X(5), class alphanumeric.
      *>   ALPHA=ABC     — PIC A(3), class ALPHABETIC (Table 2's own first row; a class SR1 does not name).
      *>   NUM=0042      — PIC 9(4), class numeric; the device image is the four stored digits.
      *>   EDIT=  42.00  — PIC ZZ9.99 is category numeric-edited, which Table 2 places in class
      *>                   ALPHANUMERIC; MOVE 42 aligns on the decimal point (042.00) and the two Z
      *>                   positions suppress the leading zero, giving " 42.00" with ONE leading space.
      *>   NAT=NAT       — PIC N(3), class national.
      *>   GRP=GHIJ      — an alphanumeric group is class alphanumeric (§2023:8.5.2.1); its content is the concatenation
      *>                   of its subordinates.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPADM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-ALNUM PIC X(5) VALUE "HELLO".
       01 WS-ALPHA PIC A(3) VALUE "ABC".
       01 WS-NUM   PIC 9(4) VALUE 42.
       01 WS-EDIT  PIC ZZ9.99.
       01 WS-NAT   PIC N(3) VALUE N"NAT".
       01 WS-GRP.
          05 WS-G1 PIC X(2) VALUE "GH".
          05 WS-G2 PIC X(2) VALUE "IJ".
       PROCEDURE DIVISION.
       MAIN.
           MOVE 42 TO WS-EDIT
           DISPLAY "ALNUM=" WS-ALNUM
           DISPLAY "ALPHA=" WS-ALPHA
           DISPLAY "NUM=" WS-NUM
           DISPLAY "EDIT=" WS-EDIT
           DISPLAY "NAT=" WS-NAT
           DISPLAY "GRP=" WS-GRP
           GOBACK.
END PROGRAM L1DSPADM.
*>--- test
*> id: message-tag-refused-display
*> rules: [SR-14.9.11.3-1]
*> portable: unverified
*>---
      *> kb/Work PB4740 - a message tag (USAGE MESSAGE-TAG, ISO 13.18.60.4 GR9: class and category message-tag) in a position its rules refuse.
      *> ISO 14.9.11.3 SR1: "Identifier-1 shall not reference a data item of class message-tag, object, or
      *> pointer." (cite.py --check 14.9.11.3 OK, SR 1.)
      *> DISPLAY of a message tag is refused; it can fail only if the class lattice does not decide a message tag.
      *> Refused at 2023, where USAGE MESSAGE-TAG exists (8.9; Annex E.2 item 25); below it the entry draws the COBOL0900 introduction gate (pb916-message-tag-introduction).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NEGMESSAGETAGREFUSEDDISPLAY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE MESSAGE-TAG.
       01 N PIC 9(4).
       01 U PIC X(8).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY T
           STOP RUN.
       END PROGRAM NEGMESSAGETAGREFUSEDDISPLAY.
*>--- test
*> id: pb135_oo_environment
*> rules: [SR-14.9.11.3-2]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB135 - the OO environment plumbing whole. (1) 10.6.1 prints [options-paragraph] in
      *> every skeleton: the CLASS-level OPTIONS DEFAULT ROUNDED MODE NEAREST-EVEN reaches M1's bare
      *> ROUNDED (COMPUTE 5/2 -> 2, nearest-even; the old grammar made the paragraph a bare parse error),
      *> and M2's OWN paragraph overrides per 11.9.4 GR1 for ITS body only (5/2 -> 3, nearest-away) with
      *> no leak back. (2) The class SPECIAL-NAMES device mnemonic (SYSOUT IS MYCONSOLE) resolves inside
      *> a method - the old MnemonicRegistry walk never met the class configuration (COBOL0817 on
      *> legal source) while the SWITCH map from the SAME rule resolved. Derived: CLS-EVEN=0002,
      *> MTH-AWAY=0003.
       IDENTIFICATION DIVISION.
       CLASS-ID. CPB135 INHERITS FROM BASE.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-EVEN.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSOUT IS MYCONSOLE.
       REPOSITORY.
           CLASS BASE
           CLASS CPB135.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       IDENTIFICATION DIVISION.
       METHOD-ID. M1.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
       P.
           COMPUTE X ROUNDED = 5 / 2
           DISPLAY "CLS-EVEN=" X UPON MYCONSOLE
           GOBACK.
       END METHOD M1.
       IDENTIFICATION DIVISION.
       METHOD-ID. M2.
       OPTIONS.
           DEFAULT ROUNDED MODE IS NEAREST-AWAY-FROM-ZERO.
       DATA DIVISION.
       LOCAL-STORAGE SECTION.
       01 X PIC 9(4).
       PROCEDURE DIVISION.
       P.
           COMPUTE X ROUNDED = 5 / 2
           DISPLAY "MTH-AWAY=" X
           GOBACK.
       END METHOD M2.
       END OBJECT.
       END CLASS CPB135.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB135M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS CPB135.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE CPB135.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE CPB135 "NEW" RETURNING O
           INVOKE O "M1"
           INVOKE O "M2"
           GOBACK.
       END PROGRAM PB135M.
