      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1-invoke-dotnet-class-new
      *> rules: [DOC-A.1-101, GR-14.9.23.4-2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.23.4 GR2b — "If the method to be invoked is a
      *> non-COBOL method, the behavior of the INVOKE statement is
      *> implementor-defined." (cite.py --check 14.9.23.4 OK, GR 2.)
      *> Annex A.1 item 101 requires that behavior be documented. The
      *> documented determination (docs/CONFORMANCE.md DOC-A.1-101): "A
      *> non-COBOL method is never invoked: WiseOwl COBOL provides no way to
      *> designate one ... A REPOSITORY class specifier whose
      *> externalized name is a .NET type (CLASS SB AS
      *> "System.Text.StringBuilder") does not bind to that type:
      *> INVOKE SB "NEW" ... is the compile-time error COBOL0823".
      *> This fixture is that sentence as a program: the documented
      *> behavior is a compile-time rejection, so the witness is a
      *> negative. Its twin l1-invoke-dotnet-member-typed pins the
      *> second documented arm (a .NET member name on a typed
      *> receiver, COBOL0825).
      *> Expected: COBOL0823.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IV101A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS SB AS "System.Text.StringBuilder".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE SB "NEW" RETURNING U
           STOP RUN.
      *>--- test
      *> id: l1-invoke-dotnet-member-typed
      *> rules: [DOC-A.1-101, GR-14.9.23.4-2]
      *> portable: unverified
      *>---
      *> ISO §2023:14.9.23.4 GR2b — "If the method to be invoked is a
      *> non-COBOL method, the behavior of the INVOKE statement is
      *> implementor-defined." (cite.py --check 14.9.23.4 OK, GR 2.)
      *> Annex A.1 item 101 requires that behavior be documented. The
      *> documented determination (docs/CONFORMANCE.md DOC-A.1-101): the
      *> members every .NET object carries (ToString, GetHashCode,
      *> Equals, ...) "are not methods of a COBOL object: on a typed
      *> receiver INVOKE T "ToString" is the compile-time error
      *> COBOL0825 (§2023:14.9.23.3 SR4b)".
      *> SR4 b) (cite.py --check 14.9.23.3 OK, SR 4): "If identifier-1
      *> references an object reference described with an
      *> object-class-name without the FACTORY phrase, literal-1 shall
      *> be the name of a method contained in the instance interface of
      *> that object-class-name." Class L1IV101K (and BASE, which it
      *> inherits) declares no method ToString, so the name is outside
      *> the instance interface and the INVOKE is REJECTED — the .NET
      *> System.Object.ToString every runtime object has is NOT reached.
      *> Expected: COBOL0825.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IV101B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1IV101K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T USAGE OBJECT REFERENCE L1IV101K.
       PROCEDURE DIVISION.
       MAIN.
           INVOKE L1IV101K "NEW" RETURNING T
           INVOKE T "ToString"
           STOP RUN.
       END PROGRAM L1IV101B.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1IV101K INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "HELLO".
       END METHOD HELLO.
       END OBJECT.
       END CLASS L1IV101K.
      *>--- test
      *> id: l1_invoke_dotnet_member_universal
      *> rules: [DOC-A.1-101, GR-14.9.23.4-2]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:14.9.23.4 GR2b — a non-COBOL method is never invoked:
      *> the universal-receiver arm of the DOC-A.1-101 determination.
      *> RULE (cite.py --check 14.9.23.4 OK, GR 2 b)): "If the method
      *> to be invoked is a non-COBOL method, the behavior of the INVOKE
      *> statement is implementor-defined." Annex A.1 item 101 requires
      *> it documented; docs/CONFORMANCE.md DOC-A.1-101 determines: "on
      *> a universal object reference ... the runtime dispatch searches
      *> only the COBOL-declared methods of the object's class
      *> hierarchy, finds none, and sets EC-OO-METHOD".
      *> THE ARM AT RISK: every .NET object carries System.Object's
      *> ToString. A universal receiver defers method location to run
      *> time (SR4 applies only to a non-universal identifier-1:
      *> cite.py --check 14.9.23.3 OK, SR 4), so no syntax rule stops
      *> INVOKE U "ToString" and only the documented determination
      *> decides whether the .NET member is reached.
      *> DERIVATION of every .out line:
      *>   L1IV101V declares only HELLO; BASE's instance interface is
      *>   FactoryObject only (§2023:16.2, cite.py OK). Method resolution
      *>   (§2023:9.3.6, cite.py OK, step 6): "otherwise, the EC-OO-METHOD
      *>   exception condition is set to exist." §2023:14.9.23.4 GR7b
      *>   (cite.py OK): "If the method is not found ... the
      *>   EC-OO-METHOD exception condition is set to exist, the method
      *>   invocation is not successful, and execution continues as
      *>   specified in General rule 7g."
      *>   EC-OO-METHOD is fatal (Table 13); the >>TURN enables it, so
      *>   §2023:14.6.13.1.3 GR5 (cite.py OK) runs the USE declarative:
      *>   EC-OO-METHOD      printed by the declarative.
      *>   RESUME AT NEXT STATEMENT (§2023:14.9.33.4 GR2a 1., cite.py OK):
      *>   the applicable statement is the INVOKE itself, so control
      *>   continues after it:
      *>   AFTER             printed by the next statement.
      *> An implementation that reached System.Object.ToString would
      *> print AFTER alone.
      *> 2002 dir: INVOKE, >>TURN, USE EXCEPTION CONDITION and RESUME
      *> are COBOL-2002.
       >>TURN EC-OO-METHOD CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1IV101U.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS L1IV101V.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 U USAGE OBJECT REFERENCE.
       PROCEDURE DIVISION.
       DECLARATIVES.
       HM SECTION.
           USE AFTER EXCEPTION CONDITION EC-OO-METHOD.
       HM-P.
           DISPLAY "EC-OO-METHOD".
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M-P.
           INVOKE L1IV101V "NEW" RETURNING U
           INVOKE U "ToString"
           DISPLAY "AFTER"
           STOP RUN.
       END PROGRAM L1IV101U.
       IDENTIFICATION DIVISION.
       CLASS-ID. L1IV101V INHERITS FROM BASE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS BASE.
       IDENTIFICATION DIVISION.
       OBJECT.
       PROCEDURE DIVISION.
       METHOD-ID. HELLO.
       PROCEDURE DIVISION.
       P-MAIN.
           DISPLAY "HELLO".
       END METHOD HELLO.
       END OBJECT.
       END CLASS L1IV101V.
      *>--- test
      *> id: pb1542_code_set_unrepresentable_85
      *> rules: [DOC-A.1-110, DOC-A.1-187]
      *> accept: [85]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1542CS.
      *> ISO/IEC 1989:2023 §2023:13.18.13.4 GR6b — "On output, each
      *> native coded character in the record is replaced for the
      *> storage medium with its associated coded character as defined
      *> in the alphabet being used" — at the output STATEMENT
      *> (kb/Work PB1150, PB1542).
      *>
      *> A character with NO associated coded character in the
      *> CODE-SET alphabet cannot be replaced, so the WRITE or REWRITE
      *> is unsuccessful with the implementor-defined I-O status '91'
      *> (§2023:9.1.13.11 GR1; docs/CONFORMANCE.md DOC-A.1-110 — the
      *> same condition, and status, as a character with no byte image
      *> in a file with no CODE-SET), nothing reaches the medium and
      *> the record area is unaffected (§2023:14.9.51.4 GR15, §2023:14.9.35.4
      *> GR14). STANDARD-1 / STANDARD-2 are ISO/IEC 646 IRV, 128
      *> characters (§2023:12.3.7.4 GR7 c; DOC-A.1-187); EBCDIC is CCSID 37,
      *> 256 characters, all of U+0000-U+00FF.
      *>
      *> Why each leg can fail:
      *>  SQ-E / SQ-EURO - U+00E9 / U+20AC are not ISO 646 characters:
      *>        '91' and the area still holds them (ORD 234 / 8365).
      *>        The defect wrote X'E9' with '00' (PB1542).
      *>  SQ-RAW - the medium holds exactly "AB~" (the refused records
      *>        released nothing), read through a description with no
      *>        CODE-SET: ORD 66 / 127, then '10'.
      *>  SQ-IN / SQ-REWR - a medium byte OUTSIDE the set (X'E9',
      *>        written with no CODE-SET) READs as the native character
      *>        of the same value, '00' (the determination: no rule
      *>        names a READ condition); REWRITing it unchanged is the
      *>        output rule again - '91'; the next REWRITE, of IRV
      *>        characters, is '43' because the refused REWRITE is now
      *>        the immediately previous statement (§2023:14.9.35.4 GR5), so
      *>        the medium still holds X'E9' (SQ-AFTER).
      *>  Only SEQUENTIAL files carry the clause: a RELATIVE or
      *>        INDEXED file description entry is Format 2, which
      *>        prints no CODE-SET clause (§2023:13.4.5.3 SR7; kb/Work
      *>        PB1238 refuses it, COBOL2604).
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET S1 IS STANDARD-1
           ALPHABET S2 IS STANDARD-2
           ALPHABET EB IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT SQ ASSIGN TO "pb1542cs-s.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS FS.
           SELECT SQRAW ASSIGN TO "pb1542cs-s.dat"
               ORGANIZATION SEQUENTIAL FILE STATUS FW.
       DATA DIVISION.
       FILE SECTION.
       FD SQ CODE-SET IS S2.
       01 SR PIC X(3).
       FD SQRAW.
       01 SW PIC X(3).
       WORKING-STORAGE SECTION.
       01  WORD1              PIC 9(9).
       01  WORD2              PIC 9(9).
       01 FS PIC XX.
       01 FW PIC XX.
       01  WORD1-E PIC ZZZZZZZZ9.
       01  WORD2-E PIC ZZZZZZZZ9.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT SQ.
           MOVE "AB~" TO SR.
           WRITE SR.
           DISPLAY "SQ-TILDE=" FS.
           MOVE "AéB" TO SR.
           WRITE SR.
           COMPUTE WORD1 = FUNCTION ORD(SR(2:1))
           MOVE WORD1 TO WORD1-E
           DISPLAY "SQ-E=" FS " " WORD1-E.
           MOVE "A€B" TO SR.
           WRITE SR.
           COMPUTE WORD1 = FUNCTION ORD(SR(2:1))
           MOVE WORD1 TO WORD1-E
           DISPLAY "SQ-EURO=" FS " " WORD1-E.
           CLOSE SQ.
           OPEN INPUT SQRAW.
           READ SQRAW AT END CONTINUE END-READ
           .
           COMPUTE WORD1 = FUNCTION ORD(SW(1:1))
           COMPUTE WORD2 = FUNCTION ORD(SW(3:1))
           MOVE WORD1 TO WORD1-E
           MOVE WORD2 TO WORD2-E
           DISPLAY "SQ-RAW=" FW " " WORD1-E
               " " WORD2-E.
           READ SQRAW AT END CONTINUE END-READ
           .
           DISPLAY "SQ-RAW2=" FW.
           CLOSE SQRAW.
           OPEN OUTPUT SQRAW.
           MOVE "XéY" TO SW.
           WRITE SW.
           CLOSE SQRAW.
           OPEN I-O SQ.
           READ SQ AT END CONTINUE END-READ
           .
           COMPUTE WORD1 = FUNCTION ORD(SR(2:1))
           MOVE WORD1 TO WORD1-E
           DISPLAY "SQ-IN=" FS " " WORD1-E.
           REWRITE SR.
           DISPLAY "SQ-REWR=" FS.
           MOVE "XYZ" TO SR.
           REWRITE SR.
           DISPLAY "SQ-REWR2=" FS.
           CLOSE SQ.
           OPEN INPUT SQRAW.
           READ SQRAW AT END CONTINUE END-READ
           .
           DISPLAY "SQ-AFTER=" FW " " SW.
           CLOSE SQRAW.
           EXIT PROGRAM.
       END PROGRAM PB1542CS.
      *>--- test
      *> id: pb1540_ls_lone_cr_is_data
      *> rules: [DOC-A.1-114, DOC-A.1-146]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> kb/Work PB1540 -- the LINE SEQUENTIAL line delimiter, as READ
      *> sees it (Annex A.1 item 114, docs/CONFORMANCE.md DOC-A.1-114).
      *>   python scripts/spec/cite.py --check 12.4.5.10.3 "Each record
      *>   in a line sequential file is terminated by an
      *>   implementor-defined line delimiter"
      *>                                        -> OK  §2023:12.4.5.10.3 GR2
      *>   python scripts/spec/cite.py --check 14.9.30.4 "contains one
      *>   or more characters not in the implementor-defined character
      *>   set for a line sequential file, the I-O status in the read
      *>   file connector is set to '09'"      -> OK  §2023:14.9.30.4 GR16
      *> The determination: a READ ends a record at an LF, or at a CR LF
      *> pair, on every host; a lone CR is record DATA (GnuCOBOL's rule,
      *> CLAUDE.md rule 1). The file is written byte by byte through a
      *> one-character record sequential FD (§2023:12.4.5.10.3 GR3):
      *>   A B CR C D LF E F CR LF G H        (no final delimiter)
      *> so the line sequential READs deliver ABxCD (x = the CR, shown
      *> here as "<") with '09' -- CR is outside the line sequential
      *> character set (item 115, §2023:14.9.30.4 GR16) -- then EF with
      *> '00' (its CR LF pair is one delimiter), then GH with '00' (a
      *> final line ends at the end of the file), then the at-end '10'.
      *> Before PB1540 the lone CR ended a record: AB, CD, EF, GH.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1540CR.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT BY-OUT ASSIGN TO "pb1540cr.txt"
               ORGANIZATION IS SEQUENTIAL.
           SELECT LS-IN ASSIGN TO "pb1540cr.txt"
               ORGANIZATION IS LINE SEQUENTIAL FILE STATUS IS ST.
       DATA DIVISION.
       FILE SECTION.
       FD BY-OUT.
       01 BY-REC PIC X.
       FD LS-IN.
       01 LS-REC PIC X(5).
       WORKING-STORAGE SECTION.
       01 ST     PIC XX.
       01 WS-BYTES.
          05 FILLER PIC X VALUE "A".
          05 FILLER PIC X VALUE "B".
          05 FILLER PIC X VALUE X"0D".
          05 FILLER PIC X VALUE "C".
          05 FILLER PIC X VALUE "D".
          05 FILLER PIC X VALUE X"0A".
          05 FILLER PIC X VALUE "E".
          05 FILLER PIC X VALUE "F".
          05 FILLER PIC X VALUE X"0D".
          05 FILLER PIC X VALUE X"0A".
          05 FILLER PIC X VALUE "G".
          05 FILLER PIC X VALUE "H".
       01 WS-BYTE-TAB REDEFINES WS-BYTES.
          05 WS-BYTE PIC X OCCURS 12 TIMES.
       01 WS-I   PIC 99.
       01 WS-EOF PIC X VALUE "N".
       01 WS-SHOW PIC X(5).
       PROCEDURE DIVISION.
       MAIN-PARA.
           OPEN OUTPUT BY-OUT
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 12
               MOVE WS-BYTE(WS-I) TO BY-REC
               WRITE BY-REC
           END-PERFORM
           CLOSE BY-OUT
           OPEN INPUT LS-IN
           PERFORM UNTIL WS-EOF = "Y"
               MOVE SPACES TO LS-REC
               READ LS-IN
                   AT END MOVE "Y" TO WS-EOF
                          DISPLAY "AT-END=" ST
                   NOT AT END
                       PERFORM SHOW-REC
                       DISPLAY "REC=" WS-SHOW " ST=" ST
               END-READ
           END-PERFORM
           CLOSE LS-IN
           GOBACK.
       SHOW-REC.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 5
               IF LS-REC(WS-I:1) = X"0D"
                   MOVE "<" TO WS-SHOW(WS-I:1)
               ELSE
                   MOVE LS-REC(WS-I:1) TO WS-SHOW(WS-I:1)
               END-IF
           END-PERFORM.
       END PROGRAM PB1540CR.
      *>--- test
      *> id: pb1542_code_set_line_sequential
      *> rules: [DOC-A.1-115, DOC-A.1-187]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1542LS.
      *> ISO/IEC 1989:2023 §2023:13.18.13.4 GR6b on a LINE SEQUENTIAL
      *> file (kb/Work PB1542). The line sequential character set of
      *> Annex A.1 item 115 (docs/CONFORMANCE.md DOC-A.1-115) is every
      *> character from U+0020 that has an image in the FILE'S coded
      *> character set - and a CODE-SET clause makes that the
      *> alphabet's set. So a record-area character the CODE-SET
      *> alphabet cannot represent is outside it:
      *>  - WRITE: unsuccessful, '71' (§2023:14.9.51.4 GR23; §2023:9.1.13.10
      *>    item 1), the organization's own value for what every other
      *>    organization answers '91';
      *>  - READ of a medium byte outside the set: successful, '09'
      *>    (§2023:14.9.30.4 GR16), the byte carried as the native character
      *>    of the same value. The line was written with NO CODE-SET,
      *>    i.e. as UTF-8 text (DOC-A.1-115, kb/Work PB1760), so the
      *>    "é" is the two bytes X'C3A9' and position 2 holds X'C3'
      *>    (ORD 196) - outside ISO/IEC 646's 128 characters.
      *> Why each leg can fail:
      *>  S1-E    - the defect wrote X'E9' with '00' (STANDARD-1 is
      *>            ISO/IEC 646 IRV, 128 characters, §2023:12.3.7.4 GR7c.
      *>  EB-EURO - the defect died of an unhandled exception; U+20AC
      *>            has no CCSID 37 code unit.
      *>  EB-E    - U+00E9 has one (X'51'): '00'.
      *>  S1-RAW  - the file holds "AB~" alone: the refused WRITE put
      *>            nothing on the medium.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET S1 IS STANDARD-1
           ALPHABET EB IS EBCDIC.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LS ASSIGN TO "pb1542ls-s.dat"
               ORGANIZATION LINE SEQUENTIAL FILE STATUS FS.
           SELECT LSRAW ASSIGN TO "pb1542ls-s.dat"
               ORGANIZATION LINE SEQUENTIAL FILE STATUS FW.
           SELECT LE ASSIGN TO "pb1542ls-e.dat"
               ORGANIZATION LINE SEQUENTIAL FILE STATUS FE.
       DATA DIVISION.
       FILE SECTION.
       FD LS CODE-SET IS S1.
       01 LR PIC X(3).
       FD LSRAW.
       01 LW PIC X(3).
       FD LE CODE-SET IS EB.
       01 ER PIC X(3).
       WORKING-STORAGE SECTION.
       01 FS PIC XX.
       01 FW PIC XX.
       01 FE PIC XX.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT LS.
           MOVE "AéB" TO LR.
           WRITE LR.
           DISPLAY "S1-E=" FS " " FUNCTION ORD(LR(2:1)).
           MOVE "AB~" TO LR.
           WRITE LR.
           DISPLAY "S1-TILDE=" FS.
           CLOSE LS.
           OPEN INPUT LSRAW.
           READ LSRAW.
           DISPLAY "S1-RAW=" FW " " LW.
           READ LSRAW.
           DISPLAY "S1-RAW2=" FW.
           CLOSE LSRAW.
           OPEN OUTPUT LSRAW.
           MOVE "XéY" TO LW.
           WRITE LW.
           CLOSE LSRAW.
           OPEN INPUT LS.
           READ LS.
           DISPLAY "S1-IN=" FS " " FUNCTION ORD(LR(2:1)).
           CLOSE LS.
           OPEN OUTPUT LE.
           MOVE "A€B" TO ER.
           WRITE ER.
           DISPLAY "EB-EURO=" FE " " FUNCTION ORD(ER(2:1)).
           MOVE "AéB" TO ER.
           WRITE ER.
           DISPLAY "EB-E=" FE.
           CLOSE LE.
           OPEN INPUT LE.
           READ LE.
           DISPLAY "EB-READ=" FE " " FUNCTION ORD(ER(2:1)).
           CLOSE LE.
           GOBACK.
       END PROGRAM PB1542LS.
      *>--- test
      *> id: pb2671_omitted_formal_category_default
      *> rules: [DOC-A.1-116]
      *> accept: [2002]
      *> portable: unverified
      *> main: yes
      *>---
      *> kb/Work PB2671 - an OMITTED formal read with no checking
      *> enabled reads its CATEGORY-DEFAULT value, the value the same
      *> formal holds unbound at the main-program entry, whatever its
      *> category, usage or storage (a carrier, or an AREA because it
      *> is addressed, a group or floating-point).
      *> Rules (cite.py OK):
      *>  OK 14.9.4.4 11) the omitted-argument condition is true
      *>  OK 14.9.4.4 12) "If a parameter for which the
      *>     omitted-argument condition is true is referenced in a
      *>     called program, except as an argument or in the
      *>     omitted-argument condition, the EC-PROGRAM-ARG-OMITTED
      *>     exception condition is set to exist" - checking is not
      *>     enabled here, so the reference reads what the
      *>     implementation documents.
      *> Documented determination (docs/CONFORMANCE.md DOC-A.1-141,
      *> omission of parameters; DOC-A.1-116): the reference reads
      *> the category default - spaces for an alphanumeric, national
      *> or edited item, zeros for a boolean item, zero for a
      *> numeric item of any usage, a group's from its elementary
      *> items.
      *> Derivation: every PB2671OA formal is ADDRESS OF-referenced
      *> or is a group or floating-point item (an AREA formal); in
      *> PB2671OB only L5 and L6 are areas and the rest are
      *> carriers. Each line names what its comparison proves:
      *>   N1/N2 national and national-edited = SPACES -> SP
      *>   D3 display, P4 packed, F5 COMP-2 = 0        -> ZERO
      *>   G6 group: national leaf SPACES, numeric 0   -> OK
      *>   X7 alphanumeric = SPACES                    -> SP
      *>   B8 boolean PIC 1(3) displays its zeros      -> [000]
      *> Before PB2671 an omitted AREA national formal read its
      *> space-filled cell as byte pairs (NOT SPACES), an omitted
      *> AREA numeric read spaces, and an omitted carrier read the
      *> empty string.
      *> kb/Work PB2103 - 12.3.8.3 SR14: the callees' definitions follow
      *> the REPOSITORY paragraph, so the program prototype definitions
      *> ahead of every unit (10.6.2 SR1) supply GR10 b)'s details.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2671OA IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC N(2).
       01 L2 PIC NNBN.
       01 L3 PIC 9(3).
       01 L4 PIC S9(5) COMP-3.
       01 L5 COMP-2.
       01 L6.
          05 L6N PIC N(2).
          05 L6D PIC 9(2).
       01 L7 PIC X(3).
       01 L8 PIC 1(3).
       PROCEDURE DIVISION USING OPTIONAL L1 OPTIONAL L2 OPTIONAL L3
               OPTIONAL L4 OPTIONAL L5 OPTIONAL L6 OPTIONAL L7
               OPTIONAL L8.
       END PROGRAM PB2671OA.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2671OB IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC N(2).
       01 L2 PIC NNBN.
       01 L3 PIC 9(3).
       01 L4 PIC S9(5) COMP-3.
       01 L5 COMP-2.
       01 L6.
          05 L6N PIC N(2).
          05 L6D PIC 9(2).
       01 L7 PIC X(3).
       01 L8 PIC 1(3).
       PROCEDURE DIVISION USING OPTIONAL L1 OPTIONAL L2 OPTIONAL L3
               OPTIONAL L4 OPTIONAL L5 OPTIONAL L6 OPTIONAL L7
               OPTIONAL L8.
       END PROGRAM PB2671OB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2671OM.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM PB2671OA
           PROGRAM PB2671OB.
       PROCEDURE DIVISION.
           DISPLAY "AREA FORMALS"
           CALL "PB2671OA" AS PB2671OA USING OMITTED OMITTED OMITTED
               OMITTED OMITTED OMITTED OMITTED OMITTED
           DISPLAY "CARRIER FORMALS"
           CALL "PB2671OB" AS PB2671OB USING OMITTED OMITTED OMITTED
               OMITTED OMITTED OMITTED OMITTED OMITTED
           STOP RUN.
       END PROGRAM PB2671OM.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2671OA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P USAGE POINTER.
       LINKAGE SECTION.
       01 L1 PIC N(2).
       01 L2 PIC NNBN.
       01 L3 PIC 9(3).
       01 L4 PIC S9(5) COMP-3.
       01 L5 COMP-2.
       01 L6.
          05 L6N PIC N(2).
          05 L6D PIC 9(2).
       01 L7 PIC X(3).
       01 L8 PIC 1(3).
       PROCEDURE DIVISION USING OPTIONAL L1 OPTIONAL L2 OPTIONAL L3
               OPTIONAL L4 OPTIONAL L5 OPTIONAL L6 OPTIONAL L7
               OPTIONAL L8.
           SET P TO ADDRESS OF L1
           SET P TO ADDRESS OF L2
           SET P TO ADDRESS OF L3
           SET P TO ADDRESS OF L4
           SET P TO ADDRESS OF L5
           SET P TO ADDRESS OF L7
           SET P TO ADDRESS OF L8
           PERFORM SHOW
           GOBACK.
       SHOW.
           IF L1 = SPACES DISPLAY "N1 SP" ELSE DISPLAY "N1 BAD" END-IF
           IF L2 = SPACES DISPLAY "N2 SP" ELSE DISPLAY "N2 BAD" END-IF
           IF L3 = 0 DISPLAY "D3 ZERO" ELSE DISPLAY "D3 BAD" END-IF
           IF L4 = 0 DISPLAY "P4 ZERO" ELSE DISPLAY "P4 BAD" END-IF
           IF L5 = 0 DISPLAY "F5 ZERO" ELSE DISPLAY "F5 BAD" END-IF
           IF L6N = SPACES AND L6D = 0
               DISPLAY "G6 OK"
           ELSE
               DISPLAY "G6 BAD"
           END-IF
           IF L7 = SPACES DISPLAY "X7 SP" ELSE DISPLAY "X7 BAD" END-IF
           DISPLAY "B8 [" L8 "]".
       END PROGRAM PB2671OA.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2671OB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L1 PIC N(2).
       01 L2 PIC NNBN.
       01 L3 PIC 9(3).
       01 L4 PIC S9(5) COMP-3.
       01 L5 COMP-2.
       01 L6.
          05 L6N PIC N(2).
          05 L6D PIC 9(2).
       01 L7 PIC X(3).
       01 L8 PIC 1(3).
       PROCEDURE DIVISION USING OPTIONAL L1 OPTIONAL L2 OPTIONAL L3
               OPTIONAL L4 OPTIONAL L5 OPTIONAL L6 OPTIONAL L7
               OPTIONAL L8.
           PERFORM SHOW
           GOBACK.
       SHOW.
           IF L1 = SPACES DISPLAY "N1 SP" ELSE DISPLAY "N1 BAD" END-IF
           IF L2 = SPACES DISPLAY "N2 SP" ELSE DISPLAY "N2 BAD" END-IF
           IF L3 = 0 DISPLAY "D3 ZERO" ELSE DISPLAY "D3 BAD" END-IF
           IF L4 = 0 DISPLAY "P4 ZERO" ELSE DISPLAY "P4 BAD" END-IF
           IF L5 = 0 DISPLAY "F5 ZERO" ELSE DISPLAY "F5 BAD" END-IF
           IF L6N = SPACES AND L6D = 0
               DISPLAY "G6 OK"
           ELSE
               DISPLAY "G6 BAD"
           END-IF
           IF L7 = SPACES DISPLAY "X7 SP" ELSE DISPLAY "X7 BAD" END-IF
           DISPLAY "B8 [" L8 "]".
       END PROGRAM PB2671OB.
      *>--- test
      *> id: pb373_object_computer_name_inert
      *> rules: [DOC-A.1-126, DOC-A.1-127]
      *> accept: [2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> ISO §2023:12.3.6.4 GR2 — computer-name-1 identifies NO equipment
      *> configuration (Annex A.1 item 127, optional): DOC-A.1-127.
      *>
      *> GR2: "Computer-name-1 may provide a means for identifying
      *> equipment configuration, in which case computer-name-1 and
      *> its implied configuration are specified by each implementor."
      *> A.1's preamble makes the item OPTIONAL ("The element may be
      *> provided at the implementor's option") and conditions the
      *> documentation duty on provision ("If the element is provided
      *> by the implementor, the implementor's user documentation
      *> shall document the element"); §2023:4.2.5 is the conformance
      *> clause that governs the A.1 list.
      *>
      *> CONFORMANCE.md §7 DOC-A.1-127 makes TWO claims and this file
      *> asserts BOTH:
      *>   (1) there is ONE object computer whether the name is
      *>       present (GR2), absent (GR3), or the paragraph is
      *>       omitted (GR4)                    — PART 1 below
      *>   (2) "the clauses that follow it (PROGRAM COLLATING
      *>       SEQUENCE; CHARACTER CLASSIFICATION) behave identically
      *>       with or without a name"          — PART 2 below
      *>
      *> ================= PART 1 — one object computer ============
      *> THE CLAIM IS AN INVARIANCE, NOT "IT COMPILES".  So this
      *> measures the same equipment-configuration facts in FOUR
      *> source shapes of one compilation group and compares them:
      *>   L1OCW01  OBJECT-COMPUTER. WISE-OWL-9000.  a name (GR2)
      *>   L1OCW02  OBJECT-COMPUTER. ACME-4381.      a DIFFERENT name
      *>   L1OCW03  OBJECT-COMPUTER.                 no name (GR3)
      *>   L1OCW04  no OBJECT-COMPUTER paragraph     (GR4)
      *> §2023:12.3.6.3 SR4 lets L1OCW03's second period go.  A name-keyed
      *> equipment configuration — exactly what GR2 permits an
      *> implementor to provide — is what would make L1OCW02 answer
      *> differently from L1OCW01.
      *> The four are SEPARATE outermost source units, so GR1's
      *> containment rule ("...and to any source unit contained
      *> within that source unit") carries no configuration between
      *> them: each leg answers on its own paragraph alone.
      *>
      *> The signature holds the facts an implied equipment
      *> configuration fixes: FUNCTION BYTE-LENGTH of a group holding
      *> BINARY-LONG and BINARY-DOUBLE (§2023:13.18.60.4 GR21 — "The
      *> representation and length ... is implementor-defined"),
      *> FUNCTION ORD of a native character, a runtime relation under
      *> the native alphanumeric program collating sequence
      *> (§2023:12.3.6.4 GR10) and a runtime class condition under the
      *> character classification in effect (§2023:12.3.6.4 GR6).  No
      *> implementor-defined VALUE is pinned — only that all four
      *> legs agree.
      *>
      *> ============ PART 2 — the clauses AFTER the name ==========
      *> ⛔ PART 1 ALONE ASSERTS ONLY HALF THE DETERMINATION.  Legs
      *> 01–04 all run under the DEFAULT arms — GR10 (no PROGRAM
      *> COLLATING SEQUENCE clause) and GR6 (no CHARACTER
      *> CLASSIFICATION clause) — which are precisely the branches
      *> that apply BECAUSE no clause is written, so they say nothing
      *> about claim (2).  Two more pairs do:
      *>   L1OCW05  OBJECT-COMPUTER. WISE-OWL-9000
      *>                PROGRAM COLLATING SEQUENCE IS REV.
      *>   L1OCW06  OBJECT-COMPUTER.
      *>                PROGRAM COLLATING SEQUENCE IS REV.
      *>   L1OCW07  OBJECT-COMPUTER. WISE-OWL-9000
      *>                CHARACTER CLASSIFICATION IS TR.
      *>   L1OCW08  OBJECT-COMPUTER.
      *>                CHARACTER CLASSIFICATION IS TR.
      *> This is the shape that has actually broken once: kb/Work
      *> PB78 — `OBJECT-COMPUTER. PROGRAM COLLATING SEQUENCE IS REV.`
      *> was "unexpected 'PROGRAM'" because the grammar hung the
      *> clause off a REQUIRED name.  A name-keyed configuration
      *> would bite here first.
      *>
      *> PCS legs — §2023:12.3.6.4 GR9 ("When the PROGRAM COLLATING
      *> SEQUENCE clause is specified, the initial alphanumeric
      *> program collating sequence is the collating sequence
      *> associated with alphabet-name-1") and GR11 ("The
      *> alphanumeric program collating sequence and national program
      *> collating sequence are used to determine the truth value of
      *> any alphanumeric comparisons and national comparisons").
      *> ALPHABET REV IS "B" "A" puts "B" in position 1 and "A" in
      *> position 2, so `IF X > "B"` is TRUE for X = "A" under REV
      *> and FALSE under the native sequence — the same observable
      *> conformance-suite/cases/12.3.5-SOURCE-COMPUTER/pb78_object_computer_optional_name
      *> already pins.  Both legs must answer REV; the ELSE branch
      *> prints NATIVE, and a CALL that never ran leaves the flag 0
      *> and also prints NATIVE, so the leg fails LOUDLY.
      *>
      *> CC legs — §2023:12.3.6.4 GR5 a ("If locale-name-1 is specified,
      *> the initial alphanumeric character classification is the
      *> character classification associated with locale-name-1") and
      *> GR7 a ("the uppercase and lowercase mappings of characters
      *> for the UPPER-CASE and LOWER-CASE intrinsic functions").
      *> The two legs are compared to EACH OTHER, never to a pinned
      *> Turkish value: §2023:8.2.1 makes locale availability a runtime
      *> property, so if "tr-TR" is absent both legs fall back
      *> identically and the invariance still holds.  That keeps the
      *> golden environment-independent while still measuring the
      *> clause rather than GR6's default.  CC-NONZERO guards the
      *> vacuous case in which neither CALL ran.
      *>
      *> CONTROL LEG: the driver also compares its signature with a
      *> deliberately perturbed copy, so a green run cannot be a
      *> comparison that never reports a difference.  SIG-NONZERO
      *> guards a signature that is vacuously equal because nothing
      *> was computed; ALPHA-LOWER is pinned by §2023:8.8.4.4.4 GR3c.2
      *> ("a" is a lowercase letter and no locale is in effect).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OCW01.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISE-OWL-9000.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
           05 WS-G-A   PIC X(3).
           05 WS-G-L   USAGE BINARY-LONG.
           05 WS-G-D   USAGE BINARY-DOUBLE.
       01 WS-UP        PIC X VALUE "A".
       01 WS-UP2       PIC X VALUE "B".
       01 WS-LOW       PIC X VALUE "a".
       01 WS-CMP       PIC 9 VALUE 0.
       01 WS-CLS       PIC 9 VALUE 0.
       01 WS-SIG-A     PIC 9(12) VALUE 0.
       01 WS-SIG-X     PIC 9(12) VALUE 0.
       01 WS-PCS       PIC 9 VALUE 0.
       01 WS-CC-A      PIC 9(5) VALUE 0.
       01 WS-CC-B      PIC 9(5) VALUE 0.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 0 TO WS-CMP
           IF WS-UP < WS-UP2
               MOVE 1 TO WS-CMP
           END-IF
           MOVE 0 TO WS-CLS
           IF WS-LOW IS ALPHABETIC-LOWER
               MOVE 1 TO WS-CLS
           END-IF
           COMPUTE WS-SIG-A = FUNCTION BYTE-LENGTH(WS-G) * 1000000
                            + FUNCTION ORD(WS-UP) * 100
                            + WS-CMP * 10 + WS-CLS
           IF WS-SIG-A > 0
               DISPLAY "SIG-NONZERO=YES"
           ELSE
               DISPLAY "SIG-NONZERO=NO"
           END-IF
           IF WS-CLS = 1
               DISPLAY "ALPHA-LOWER=YES"
           ELSE
               DISPLAY "ALPHA-LOWER=NO"
           END-IF
      *> PART 2 — PROGRAM COLLATING SEQUENCE with and without a name.
           MOVE 0 TO WS-PCS
           CALL "L1OCW05" USING WS-PCS
           IF WS-PCS = 1
               DISPLAY "PCS-WITH-NAME=REV"
           ELSE
               DISPLAY "PCS-WITH-NAME=NATIVE"
           END-IF
           MOVE 0 TO WS-PCS
           CALL "L1OCW06" USING WS-PCS
           IF WS-PCS = 1
               DISPLAY "PCS-NO-NAME=REV"
           ELSE
               DISPLAY "PCS-NO-NAME=NATIVE"
           END-IF
      *> PART 2 — CHARACTER CLASSIFICATION with and without a name.
           MOVE 0 TO WS-CC-A
           CALL "L1OCW07" USING WS-CC-A
           MOVE 0 TO WS-CC-B
           CALL "L1OCW08" USING WS-CC-B
           IF WS-CC-A > 0
               DISPLAY "CC-NONZERO=YES"
           ELSE
               DISPLAY "CC-NONZERO=NO"
           END-IF
           IF WS-CC-B = WS-CC-A
               DISPLAY "CC-NAME-VS-NO-NAME=SAME"
           ELSE
               DISPLAY "CC-NAME-VS-NO-NAME=DIFFER"
           END-IF
      *> PART 1 — the equipment-configuration signature, four shapes.
           MOVE 0 TO WS-SIG-X
           CALL "L1OCW02" USING WS-SIG-X
           IF WS-SIG-X = WS-SIG-A
               DISPLAY "OTHER-NAME=SAME"
           ELSE
               DISPLAY "OTHER-NAME=DIFFER"
           END-IF
           MOVE 0 TO WS-SIG-X
           CALL "L1OCW03" USING WS-SIG-X
           IF WS-SIG-X = WS-SIG-A
               DISPLAY "NO-NAME=SAME"
           ELSE
               DISPLAY "NO-NAME=DIFFER"
           END-IF
           MOVE 0 TO WS-SIG-X
           CALL "L1OCW04" USING WS-SIG-X
           IF WS-SIG-X = WS-SIG-A
               DISPLAY "NO-PARAGRAPH=SAME"
           ELSE
               DISPLAY "NO-PARAGRAPH=DIFFER"
           END-IF
           COMPUTE WS-SIG-X = WS-SIG-A + 1
           IF WS-SIG-X = WS-SIG-A
               DISPLAY "CONTROL=SAME"
           ELSE
               DISPLAY "CONTROL=DIFFER"
           END-IF
           STOP RUN.
       END PROGRAM L1OCW01.
      *> Leg (d) — a DIFFERENTLY SPELLED computer-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OCW02.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. ACME-4381.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
           05 WS-G-A   PIC X(3).
           05 WS-G-L   USAGE BINARY-LONG.
           05 WS-G-D   USAGE BINARY-DOUBLE.
       01 WS-UP        PIC X VALUE "A".
       01 WS-UP2       PIC X VALUE "B".
       01 WS-LOW       PIC X VALUE "a".
       01 WS-CMP       PIC 9 VALUE 0.
       01 WS-CLS       PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 LS-SIG       PIC 9(12).
       PROCEDURE DIVISION USING LS-SIG.
       SUB-PARA.
           MOVE 0 TO WS-CMP
           IF WS-UP < WS-UP2
               MOVE 1 TO WS-CMP
           END-IF
           MOVE 0 TO WS-CLS
           IF WS-LOW IS ALPHABETIC-LOWER
               MOVE 1 TO WS-CLS
           END-IF
           COMPUTE LS-SIG = FUNCTION BYTE-LENGTH(WS-G) * 1000000
                          + FUNCTION ORD(WS-UP) * 100
                          + WS-CMP * 10 + WS-CLS
           GOBACK.
       END PROGRAM L1OCW02.
      *> Leg (b) — the paragraph is present, computer-name-1 ABSENT
      *> (§2023:12.3.6.4 GR3; §2023:12.3.6.3 SR4 drops the second period).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OCW03.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
           05 WS-G-A   PIC X(3).
           05 WS-G-L   USAGE BINARY-LONG.
           05 WS-G-D   USAGE BINARY-DOUBLE.
       01 WS-UP        PIC X VALUE "A".
       01 WS-UP2       PIC X VALUE "B".
       01 WS-LOW       PIC X VALUE "a".
       01 WS-CMP       PIC 9 VALUE 0.
       01 WS-CLS       PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 LS-SIG       PIC 9(12).
       PROCEDURE DIVISION USING LS-SIG.
       SUB-PARA.
           MOVE 0 TO WS-CMP
           IF WS-UP < WS-UP2
               MOVE 1 TO WS-CMP
           END-IF
           MOVE 0 TO WS-CLS
           IF WS-LOW IS ALPHABETIC-LOWER
               MOVE 1 TO WS-CLS
           END-IF
           COMPUTE LS-SIG = FUNCTION BYTE-LENGTH(WS-G) * 1000000
                          + FUNCTION ORD(WS-UP) * 100
                          + WS-CMP * 10 + WS-CLS
           GOBACK.
       END PROGRAM L1OCW03.
      *> Leg (c) — NO OBJECT-COMPUTER paragraph at all, and no
      *> CONFIGURATION SECTION to inherit one from (§2023:12.3.6.4 GR4).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OCW04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
           05 WS-G-A   PIC X(3).
           05 WS-G-L   USAGE BINARY-LONG.
           05 WS-G-D   USAGE BINARY-DOUBLE.
       01 WS-UP        PIC X VALUE "A".
       01 WS-UP2       PIC X VALUE "B".
       01 WS-LOW       PIC X VALUE "a".
       01 WS-CMP       PIC 9 VALUE 0.
       01 WS-CLS       PIC 9 VALUE 0.
       LINKAGE SECTION.
       01 LS-SIG       PIC 9(12).
       PROCEDURE DIVISION USING LS-SIG.
       SUB-PARA.
           MOVE 0 TO WS-CMP
           IF WS-UP < WS-UP2
               MOVE 1 TO WS-CMP
           END-IF
           MOVE 0 TO WS-CLS
           IF WS-LOW IS ALPHABETIC-LOWER
               MOVE 1 TO WS-CLS
           END-IF
           COMPUTE LS-SIG = FUNCTION BYTE-LENGTH(WS-G) * 1000000
                          + FUNCTION ORD(WS-UP) * 100
                          + WS-CMP * 10 + WS-CLS
           GOBACK.
       END PROGRAM L1OCW04.
      *> PART 2 leg — PROGRAM COLLATING SEQUENCE follows a NAME.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OCW05.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISE-OWL-9000
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X            PIC X VALUE "A".
       LINKAGE SECTION.
       01 LS-PCS       PIC 9.
       PROCEDURE DIVISION USING LS-PCS.
       SUB-PARA.
           MOVE 0 TO LS-PCS
           IF X > "B"
               MOVE 1 TO LS-PCS
           END-IF
           GOBACK.
       END PROGRAM L1OCW05.
      *> PART 2 leg — the SAME clause with NO computer-name (the
      *> 2002 relaxation; kb/Work PB78).  GR9/GR11 must answer
      *> identically: that is claim (2) of the determination.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OCW06.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           PROGRAM COLLATING SEQUENCE IS REV.
       SPECIAL-NAMES.
           ALPHABET REV IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X            PIC X VALUE "A".
       LINKAGE SECTION.
       01 LS-PCS       PIC 9.
       PROCEDURE DIVISION USING LS-PCS.
       SUB-PARA.
           MOVE 0 TO LS-PCS
           IF X > "B"
               MOVE 1 TO LS-PCS
           END-IF
           GOBACK.
       END PROGRAM L1OCW06.
      *> PART 2 leg — CHARACTER CLASSIFICATION follows a NAME.
      *> The value returned is FUNCTION ORD of the first character
      *> of FUNCTION UPPER-CASE("i") (§2023:12.3.6.4 GR7a.  It is NEVER
      *> compared with a pinned Turkish code point — only with the
      *> name-less leg's answer — so the leg is correct whether or
      *> not the environment provides "tr-TR" (§2023:8.2.1 makes locale
      *> availability a RUNTIME property).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OCW07.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. WISE-OWL-9000
           CHARACTER CLASSIFICATION IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S            PIC X(4).
       LINKAGE SECTION.
       01 LS-CC        PIC 9(5).
       PROCEDURE DIVISION USING LS-CC.
       SUB-PARA.
           MOVE FUNCTION UPPER-CASE("i") TO S
           MOVE FUNCTION ORD(S(1:1)) TO LS-CC
           GOBACK.
       END PROGRAM L1OCW07.
      *> PART 2 leg — the SAME clause with NO computer-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1OCW08.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
           CHARACTER CLASSIFICATION IS TR.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S            PIC X(4).
       LINKAGE SECTION.
       01 LS-CC        PIC 9(5).
       PROCEDURE DIVISION USING LS-CC.
       SUB-PARA.
           MOVE FUNCTION UPPER-CASE("i") TO S
           MOVE FUNCTION ORD(S(1:1)) TO LS-CC
           GOBACK.
       END PROGRAM L1OCW08.
      *>--- test
      *> id: doc-a1-132-module-name-below-2023
      *> rules: [DOC-A.1-132]
      *> portable: unverified
      *>---
      *> The REJECT half of 2023/doc_a1_132_module_name_stack_deep
      *> (docs/CONFORMANCE.md DOC-A.1-132). The MODULE-NAME function
      *> (ISO 15.65) is an ISO/IEC 1989:2023 introduction, so an earlier
      *> edition refuses the reference rather than evaluate it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOCA1132N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 L     PIC 9(9).
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(FUNCTION MODULE-NAME(STACK)) TO L
           DISPLAY "L=" L
           STOP RUN.
      *>--- test
      *> id: doc_a1_132_module_name_stack_deep
      *> rules: [DOC-A.1-132]
      *> accept: [2023]
      *> portable: unverified
      *> main: yes
      *>---
      *> docs/CONFORMANCE.md DOC-A.1-132 - ISO 15.65.4 1): MODULE-NAME
      *> returns a dynamic-length elementary item, and the
      *> determination names its type: ALPHANUMERIC with the
      *> implementor-defined internal structure, so no PREFIXED
      *> length-field bound (65535 / 32767) applies. Under a PREFIXED
      *> structure a value longer than 65535 would not fit, and
      *> 15.65.4 2) would place "as much information as fits" and set
      *> EC-BOUND-FUNC-RET-VALUE.
      *> 15.65.4 9): "If the STACK keyword is specified, then the
      *> returned value is a list of module names separated by
      *> semi-colons": the CURRENT name, the ACTIVATING chain down to
      *> the TOP-LEVEL name, and a final single space for the
      *> operating environment.
      *> This RECURSIVE program (a 30-character name) CALLs itself
      *> until 2200 activations are active, so the list holds 2200
      *> names of 30 characters, each followed by ";", then " ":
      *> 2200 * 31 + 1 = 68201 characters, more than 65535. Expected:
      *> L=68201; the first 40 characters are the name, ";" and the
      *> name's first 9; no exception condition exists (31 spaces).
      *> Needs kb/Work PB2659: before it the recursion died of a stack
      *> overflow at a depth of about 250.
       >>TURN EC-ALL CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DOCA1132MODULENAMESTACKDEEPRCS RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 DEPTH PIC 9(5) VALUE 0.
       01 LIM   PIC 9(5) VALUE 2200.
       01 L     PIC 9(9).
       01 S     PIC X(40).
       PROCEDURE DIVISION.
           ADD 1 TO DEPTH
           IF DEPTH < LIM
               CALL "DOCA1132MODULENAMESTACKDEEPRCS"
           ELSE
               MOVE FUNCTION MODULE-NAME(STACK) TO S
               MOVE FUNCTION LENGTH(FUNCTION MODULE-NAME(STACK)) TO L
               DISPLAY "S=[" S "]"
               DISPLAY "L=" L
               DISPLAY "EC=[" FUNCTION EXCEPTION-STATUS "]"
           END-IF
           GOBACK.
      *>--- test
      *> id: pb2659-call-resources-below-2002
      *> rules: [DOC-A.1-14]
      *> portable: unverified
      *>---
      *> The REJECT half of 2002/pb2659_call_resources_recursion
      *> (kb/Work PB2659). ISO 14.9.4.4 GR3 c)'s EC-PROGRAM-RESOURCES
      *> is an exception condition, and exception conditions, the
      *> TURN directive that enables their checking, the RECURSIVE
      *> clause and the EXCEPTION-STATUS function are ISO/IEC
      *> 1989:2002 introductions. At COBOL-85 this source does not
      *> describe a program, so the compiler refuses the first
      *> construct the edition does not have.
       >>TURN EC-PROGRAM-RESOURCES CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2659N85 RECURSIVE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 LEVEL     PIC 9(9) VALUE 0.
       PROCEDURE DIVISION.
           ADD 1 TO LEVEL
           CALL "PB2659N85"
               ON EXCEPTION
                   DISPLAY "ON EXCEPTION " FUNCTION EXCEPTION-STATUS
           END-CALL
           GOBACK.
      *>--- test
      *> id: pb1586_tab_stops_fixed_form
      *> rules: [DOC-A.1-157]
      *> accept: [85]
      *> portable: unverified
      *> main: yes
      *>---
      * ISO/IEC 1989:2023 6.1 1) c) "The implementor shall specify the meaning of
      * lines and character positions." -> docs/CONFORMANCE.md DOC-A.1-157: a TAB
      * (U+0009) advances to the next tab stop - positions 1, 9, 17, 25, ... - and
      * occupies the one to eight positions that fill the gap (GnuCOBOL's tab-width
      * of 8, rule 1 precedence). kb/Work PB1586: a TAB was ONE position, so a line
      * written with two leading TABs put 'L' of DISPLAY in the indicator area.
      * T1: two leading TABs - DISPLAY starts at position 17 (program-text area),
      *     the indicator area (position 7) is one of the spaces the first TAB fills.
      * T2: a TAB after the six-digit sequence number fills positions 7-8, so the
      *     indicator area is a space; the second TAB fills 9-16, DISPLAY is at 17.
      * T3: a TAB at expanded position 64 advances to 72, so the text after it
      *     starts at position 73 - outside the program-text area (margin R, item
      *     158) - and is ignored. A TAB counted as one position put it INSIDE the
      *     area. The line also runs far past 255 positions: fixed form is not
      *     subject to the 255-position limit (6.1 3) a) is free form only).
      * The Area A headers (position 9) are a TAB in the sequence area.
	IDENTIFICATION DIVISION.
	PROGRAM-ID. PB1586FX.
	PROCEDURE DIVISION.
       PB4305-LEAD.
		DISPLAY "T1".
000100		DISPLAY "T2".
		DISPLAY "T3".                                   	DISPLAY "NO".ZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZZ
		STOP RUN.
