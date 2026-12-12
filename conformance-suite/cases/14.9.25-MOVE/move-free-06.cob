*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb416-move-zero-to-alphabetic
*> rules: [SR-14.9.25.3-6]
*> portable: unverified
*>---
*> kb/Work PB416, the EXPLICIT-MOVE half of the same rule — ISO 14.9.25.3 SR6, "The figurative constant ZERO
*> shall not be moved to an alphabetic data item." It is version-invariant: SR6 is a COBOL-85 rule and the
*> figurative constant ZERO and PIC A are both COBOL-85.
*> This pins a behaviour CHANGE, not only a new INITIALIZE screen. SR6 was unimplemented on BOTH paths, for
*> one structural reason: a figurative constant's Table-16 position is deliberately category-exempt
*> (8.3.3.6.4 GR4 gives ZERO no fixed category), so the table could never refuse it, and MoveTable16's header
*> left the source-shape rules "with the caller" — where MoveBinder had SR7 and SR8 and not SR6. Making
*> MoveTable16 the ONE home of the whole category-keyed validity question (because 14.9.20.3 SR4 makes
*> INITIALIZE ask it too) is what put SR6 somewhere at all. Measured before: this stored "0000" into AB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB416NMZ.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AB PIC A(4) VALUE "wxyz".
       PROCEDURE DIVISION.
       MAIN.
           MOVE ZERO TO AB.
           STOP RUN.
*>--- test
*> id: move-space-to-boolean
*> rules: [SR-14.9.25.3-7]
*> portable: unverified
*>---
*> ISO 14.9.25.3 SR7: a figurative constant whose characters are not boolean characters shall not
*> be moved to a boolean data item (ZERO is the one legal figurative - 8.3.3.6.4 GR4).
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB02.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-B PIC 1(4).
PROCEDURE DIVISION.
MAIN.
    MOVE SPACE TO W-B.
    STOP RUN.
*>--- test
*> id: pb3468-figurative-constant-boolean-below-2002
*> rules: [SR-14.9.25.3-7]
*> portable: unverified
*>---
      *> The NEGATIVE below the introducing edition of
      *> conformance-suite/cases/14.9.25-MOVE/pb3468_figurative_constant_receivers.
      *> ISO 14.9.25.3 SR7 governs a figurative constant moved to a boolean data item, and boolean data (the
      *> PICTURE symbol 1, USAGE BIT, the boolean literal B"...") is a COBOL-2002 introduction, so below 2002
      *> the receiver itself is refused at its DATA DIVISION entry and no figurative MOVE can reach it.
      *>   cite.py --check 14.9.25.3 "Any figurative constant for which the associated character or characters
      *>   are not boolean characters shall not be moved to a boolean data item" -> OK 14.9.25.3 7)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3468NEG85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B              PIC 1(5).
       PROCEDURE DIVISION.
           MOVE ZERO TO B
           DISPLAY "B=" B
           STOP RUN.
*>--- test
*> id: move-binary-to-national
*> rules: [SR-14.9.25.3-8]
*> portable: unverified
*>---
*> ISO 14.9.25.3 SR8: a BINARY-CHAR/-SHORT/-LONG/-DOUBLE sender requires a numeric or
*> numeric-edited receiver; SR10 (Table 16) applies only to cases not covered by SR8.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGNB07.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-BL USAGE BINARY-LONG VALUE 42.
01 W-N PIC N(5).
PROCEDURE DIVISION.
MAIN.
    MOVE W-BL TO W-N.
    STOP RUN.
*>--- test
*> id: pb878-invoke-content-binary-long-to-alnum
*> rules: [SR-14.9.25.3-8]
*> portable: unverified
*>---
*> ISO 1989:2023 14.8.2.3.3 rule 2d: "Otherwise, the conformance rules are the same as for a MOVE statement with
*> the argument as the sending operand and the corresponding formal parameter as the receiving operand." The
*> WHOLE MOVE question - including 14.9.25.3 SR8: "If identifier-1 references a data item described with usage
*> binary-char, binary-short, binary-long, or binary-double, identifier-2 shall reference a numeric or
*> numeric-edited item." A BINARY-LONG argument BY CONTENT to a PIC X(4) formal is therefore non-conforming.
*> kb/Work PB878: the INVOKE screen asked Table 16 alone (a hand list that admitted every integer numeric
*> sender), so this compiled clean and the method printed LK-X=[0000]. Refused with COBOL0828.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB878NOO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB878NC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 O USAGE OBJECT REFERENCE PB878NC.
       01 BL USAGE BINARY-LONG VALUE 42.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE PB878NC "NEW" RETURNING O.
           INVOKE O "TAKE" USING BY CONTENT BL.
           STOP RUN.
       END PROGRAM PB878NOO.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB878NC INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. TAKE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LK-X PIC X(4).
       PROCEDURE DIVISION USING LK-X.
       MAIN.
           DISPLAY "LK-X=[" LK-X "]".
       END METHOD TAKE.
       END OBJECT.
       END CLASS PB878NC.
*>--- test
*> id: pb878-move-binary-char-to-group
*> rules: [SR-14.9.25.3-8]
*> portable: unverified
*>---
*> ISO 1989:2023 14.9.25.3 SR8: "If identifier-1 references a data item described with usage binary-char,
*> binary-short, binary-long, or binary-double, identifier-2 shall reference a numeric or numeric-edited item."
*> A group item is neither (8.5.2.1 gives a group class and category alphanumeric, boolean or national), and SR8
*> carries no group exemption - 14.9.25.4 GR4's conversion-free group copy is Table 16's (SR10), and SR10
*> applies only "for all other cases not described in Syntax rules 8 and 9".
*> kb/Work PB878 (closing the SR8 arm kb/Work PB422 measured): the written MOVE skipped every GROUP receiver
*> before SR8 was asked, so this compiled clean and stored '065 '. MOVE now asks the one 14.9.25.3 chain
*> (MoveTable16.Validity) for every receiver, as MOVE CORRESPONDING's pairing filter already did. COBOL0819.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB878NBG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BC USAGE BINARY-CHAR VALUE 65.
       01 G.
          05 GX PIC X(4).
       PROCEDURE DIVISION.
           MOVE BC TO G
           DISPLAY "G=[" G "]"
           STOP RUN.
*>--- test
*> id: pb393-move-varlen-position-mismatch
*> rules: [SR-14.9.25.3-9]
*> portable: unverified
*>---
      *> kb/Work PB393. ISO 1989:2023 14.9.25.3 SR9 over the POSITIONAL half of the relation. 8.5.1.12.1 rule
      *> 3: "For each dynamic-length elementary item in either group there is a corresponding dynamic-length
      *> elementary item in the other group as specified in 8.5.1.12.2, Positional correspondence", and
      *> 8.5.1.12.2: "Two dynamic-length elementary items correspond if they start at the same relative byte
      *> positions within their groups." Under 8.5.1.12.3 ("all dynamic-length elementary items are considered
      *> to be of zero length") AD starts at relative byte 3 and BD at relative byte 4, so the two groups are
      *> NOT compatible and the move is refused - even though both are variable-length groups of the same
      *> collapsed length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB393NEGVLP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VA-G.
          05 AA PIC X(3) VALUE "ABC".
          05 AD PIC X DYNAMIC LENGTH.
          05 AB PIC X(2) VALUE "YZ".
       01 VB-G.
          05 BA PIC X(4).
          05 BD PIC X DYNAMIC LENGTH.
          05 BB PIC X(1).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "WXYZ" TO AD.
           MOVE VA-G TO VB-G.
           DISPLAY "BA=[" BA "]".
           STOP RUN.
*>--- test
*> id: pb393-move-varlen-to-elementary
*> rules: [SR-14.9.25.3-9]
*> portable: unverified
*>---
      *> kb/Work PB393. ISO 1989:2023 14.9.25.3 SR9: "If identifier-1 or identifier-2 references a
      *> variable-length group then these groups shall be compatible groups as specified in 8.5.1.12,
      *> Variable-length groups." 8.5.1.12.1 states the prohibition over the OTHER operand - a variable-length
      *> group "is not equivalent to an alphanumeric data item and may not undergo a comparison or a move
      *> operation, in either direction, explicitly or otherwise, unless the other operand is a compatible
      *> group" - so an ELEMENTARY receiving item can never be that other operand, whatever its size.
      *> Without this screen the program compiled clean and aborted the run unit inside a Tier-C image guard:
      *> the same hole's other rim, where a COMPATIBLE program also aborted.
      *> The DYNAMIC LENGTH clause is COBOL-2014, so the shape cannot be written below that edition.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB393NEGVLE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 VG1.
          05 VA PIC X(3).
          05 VD PIC X DYNAMIC LENGTH.
       01 FX PIC X(10).
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "QQ" TO VD.
           MOVE VG1 TO FX.
           DISPLAY "FX=[" FX "]".
           STOP RUN.
*>--- test
*> id: pb393_move_varlen_group
*> rules: [SR-14.9.25.3-9, GR-14.9.25.4-9]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB393. ISO 1989:2023 14.9.25.4 GR9 - "If both the sending operand and the receiving data item
      *> are group items and one or both is a variable-length group" - over three shapes. The operation is a
      *> STRUCTURAL walk over the two groups' 8.5.1.12 components, which the COMPARISON twin states outright
      *> (8.8.4.2.17: "when corresponding dynamic-length elementary items are encountered, the length is
      *> determined as described in 8.5.1.10.4 ... comparison continues with the next data item in each of the
      *> compatible groups"), so GR9a's "corresponding character position" is the position under 8.5.1.12.2's
      *> correspondence - the accounting in which a dynamic-length item is of zero length - and not the
      *> receiver's incidental current content length.
      *>
      *> E= GR9a, groups of EQUAL length (5 = 3+0+2 and 1+2+0+2, the dynamic item at relative byte 3 in both).
      *>    "The content of each character position that is not occupied by a corresponding table is moved to
      *>    the corresponding character position in the receiving group": the fixed run ABC|YZ lands as
      *>    RA=A, RC=BC, RB=YZ across DIFFERENT leaf boundaries, and the corresponding dynamic-length items
      *>    move per 8.5.1.10.4 ("the new value becomes the content"), R-D = PQRS.
      *> S= GR9b with the SENDING group SHORTER (fixed run 3 against 7): "each location that occupies the
      *>    excess part is space filled ... 3. All other character positions are filled with space characters"
      *>    - so TB, which lies wholly in the excess part, is four spaces while TA and T-D still take the
      *>    common part per GR9a.
      *> L= GR9b with the SENDING group LONGER (fixed run 7 against 3): "the character positions that occupy
      *>    the excess part are ignored by the operation" - UA takes MNO, U-D takes the dynamic content, and
      *>    the sender's trailing WXYZ is dropped.
      *> Z= 8.5.1.10.4's zero-length arm reached through GR9: "If the length of the sending operand is zero,
      *>    no data is moved and the new length of the dynamic-length elementary item is set to zero", so
      *>    FUNCTION LENGTH of the receiving dynamic item is 0 after a zero-length sender.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB393MVVLG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N2 PIC 9(2).
       01 GS.
          05 SA  PIC X(3) VALUE "ABC".
          05 S-D PIC X DYNAMIC LENGTH.
          05 SB  PIC X(2) VALUE "YZ".
       01 GR.
          05 RA  PIC X(1).
          05 RC  PIC X(2).
          05 R-D PIC X DYNAMIC LENGTH.
          05 RB  PIC X(2).
       01 HS.
          05 HA  PIC X(3) VALUE "JKL".
          05 H-D PIC X DYNAMIC LENGTH.
       01 TG.
          05 TA  PIC X(3) VALUE "999".
          05 T-D PIC X DYNAMIC LENGTH.
          05 TB  PIC X(4) VALUE "8888".
       01 VS.
          05 VA  PIC X(3) VALUE "MNO".
          05 V-D PIC X DYNAMIC LENGTH.
          05 VB  PIC X(4) VALUE "WXYZ".
       01 UG.
          05 UA  PIC X(3) VALUE "777".
          05 U-D PIC X DYNAMIC LENGTH.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "PQRS" TO S-D.
           MOVE GS TO GR.
           DISPLAY "E=[" RA "][" RC "][" R-D "][" RB "]".
           MOVE "DD" TO H-D.
           MOVE HS TO TG.
           DISPLAY "S=[" TA "][" T-D "][" TB "]".
           MOVE "EE" TO V-D.
           MOVE VS TO UG.
           DISPLAY "L=[" UA "][" U-D "]".
           MOVE "" TO H-D.
           MOVE HS TO TG.
           MOVE FUNCTION LENGTH (T-D) TO N2.
           DISPLAY "Z=[" TA "]" N2.
           GOBACK.
END PROGRAM PB393MVVLG.
