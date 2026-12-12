      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb690_report_line_byte_image_85
      *> rules: [DOC-A.1-159, GR-13.4.5.4-4]
      *> accept: [85, 2002]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB690RPT.
      *> ISO/IEC 1989:2023 §2023:13.4.5 FD entry GR4 (the report writer
      *> logical record structure, Annex A.1 item 159) with the file
      *> coded character set of Annex A.1 item 31 (owner decision
      *> kb/Work R47; kb/Work PB690).
      *>
      *> The determination (docs/CONFORMANCE.md DOC-A.1-159): one print
      *> line is one record, one byte per column in ISO/IEC 8859-1; a
      *> character U+0000-U+00FF is written as the byte of the same
      *> value, and a print line holding a character above U+00FF is
      *> NOT written — the write the report writer performs is
      *> unsuccessful with I-O status '91' in the report file's
      *> connector (§2023:9.1.13.11 GR1). GENERATE is not among the
      *> statements §2023:9.1.13.1 lists as setting an I-O status, so the
      *> FILE STATUS item is not stored by it; what the program can
      *> observe is the report file itself. §2023:14.9.51.4 GR15: an
      *> unsuccessful write "does not take place", its advance
      *> included — so the device stays where it was and the NEXT
      *> line's advance covers the refused line's slot: the refused
      *> detail leaves a blank line, and every later line of the page
      *> still lands on its own LINE-COUNTER line.
      *>
      *> Why each leg can fail:
      *>  LINE 1 - "A1B", ORD of column 2 = 50 ("1").
      *>  LINE 2 - BLANK: the U+20AC detail was refused. The defect
      *>           wrote "A?B" (the old print map, and Latin-1's
      *>           replacement); a device that advanced on the refused
      *>           write would close the gap and shift LINE 3 up.
      *>  LINE 3 - "AéB": U+00E9 is its own byte 0xE9, ORD 234 — the
      *>           old print map wrote every character above U+007F
      *>           as '?' (ORD 64).
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC CHARACTERS SYM-X0A SYM-X0D
               ARE 11 14.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PRT ASSIGN TO "pb690rpt.txt".
           SELECT CHK ASSIGN TO "pb690rpt.txt".
       DATA DIVISION.
       FILE SECTION.
       FD  PRT REPORT IS R-A.
       FD  CHK.
       01  CHK-REC PIC X.
       WORKING-STORAGE SECTION.
       01  WORD1              PIC 9(9).
       01  WS-EOF  PIC X     VALUE "N".
       01  WS-A    PIC X(3).
       01  WS-N    PIC 9     VALUE 0.
       01  WS-I    PIC 99    VALUE 0.
       01  WS-LINE PIC X(30) VALUE SPACES.
       01  WS-N-E PIC X.
       01  WORD1-E PIC ZZZZZZZZ9.
       REPORT SECTION.
       RD  R-A PAGE LIMIT 20 LINES.
       01  DET TYPE DE LINE PLUS 1.
           03  COLUMN 1 PIC X(3) SOURCE WS-A.
       PROCEDURE DIVISION.
       MAIN.
           OPEN OUTPUT PRT.
           INITIATE R-A.
           MOVE "A1B" TO WS-A.
           GENERATE DET.
           MOVE "A€B" TO WS-A.
           GENERATE DET.
           MOVE "AéB" TO WS-A.
           GENERATE DET.
           TERMINATE R-A.
           CLOSE PRT.
           OPEN INPUT CHK.
           PERFORM UNTIL WS-EOF = "Y"
               READ CHK
                   AT END MOVE "Y" TO WS-EOF
                   NOT AT END PERFORM TAKE-BYTE
               END-READ
           END-PERFORM.
           CLOSE CHK.
           EXIT PROGRAM.
       TAKE-BYTE.
           IF CHK-REC = SYM-X0A
               PERFORM SHOW-LINE
           ELSE
               IF CHK-REC NOT = SYM-X0D
                   ADD 1 TO WS-I
                   MOVE CHK-REC TO WS-LINE(WS-I:1)
               END-IF
           END-IF.
       SHOW-LINE.
           ADD 1 TO WS-N.
           IF WS-I = 0
               MOVE WS-N TO WS-N-E
               DISPLAY "LINE " WS-N-E " BLANK"
           ELSE
               COMPUTE WORD1 = FUNCTION ORD(WS-LINE(2:1))
               MOVE WS-N TO WS-N-E
               MOVE WORD1 TO WORD1-E
               DISPLAY "LINE " WS-N-E " [" WS-LINE(1:WS-I) "] "
                   WORD1-E
           END-IF.
           MOVE SPACES TO WS-LINE.
           MOVE 0 TO WS-I.
       END PROGRAM PB690RPT.
      *>--- test
      *> id: l1_call_foreign_module_not_located_85
      *> rules: [DOC-A.1-16]
      *> accept: [85]
      *>---
      *> ISO §2023:14.9.4.4 GR3 b)/h) (Annex A.1 item 16) — CALL of a
      *> non-COBOL program at COBOL-85: not located, ON EXCEPTION runs.
      *>   cite.py --check 14.9.4.4 "If the program being called is not a
      *>     COBOL program, the rules for program-name formation and for
      *>     locating the program are defined by the implementor." -> OK 3)
      *>   cite.py --check 14.9.4.4 "If the program cannot be located or
      *>     identifier-1 references a zero-length item, the
      *>     EC-PROGRAM-NOT-FOUND exception condition is set to exist."
      *>     -> OK 3) b)
      *>   cite.py --check 14.9.4.4 "If the exception condition is any of
      *>     the EC-PROGRAM or EC-EXTERNAL exception conditions and an ON
      *>     EXCEPTION phrase is specified in the CALL statement, control
      *>     is transferred to imperative-statement-1." -> OK 3) h) 1.
      *>   cite.py --check 14.9.4.4 "otherwise, control is transferred to
      *>     the end of the CALL statement or, if the NOT ON EXCEPTION
      *>     phrase is specified, to imperative-statement-2." -> OK 3) i)
      *> THE DETERMINATION PINNED (docs/CONFORMANCE.md DOC-A.1-16, "The
      *> same at every edition"): the runtime assembly
      *> WiseOwl.Cobol.Runtime.dll, a non-COBOL .NET assembly deployed beside
      *> every WiseOwl COBOL program, is not located by CALL.
      *> This edition has no TURN directive and no EXCEPTION-STATUS
      *> function, so only the phrase taken is observable.
      *> DERIVATION of every .out line:
      *>   SUB-RAN / SUB-CALLED   control: the contained COBOL program is
      *>       located and called (GR3 g)), then NOT ON EXCEPTION (GR3 i)).
      *>   LIT-NOT-FOUND   literal names the non-COBOL assembly: not
      *>       located (GR3 b)), ON EXCEPTION runs (GR3 h) 1.), NOT ON
      *>       EXCEPTION does not.
      *>   ID-NOT-FOUND    the same name held in an identifier.
      *>   END             control continues after each CALL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CNC85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAME PIC X(21) VALUE "WiseOwl.Cobol.Runtime".
       PROCEDURE DIVISION.
       MAIN-PARA.
           CALL "L1CNC85S"
               ON EXCEPTION DISPLAY "SUB-NOT-FOUND"
               NOT ON EXCEPTION DISPLAY "SUB-CALLED"
           END-CALL
           CALL "WiseOwl.Cobol.Runtime"
               ON EXCEPTION DISPLAY "LIT-NOT-FOUND"
               NOT ON EXCEPTION DISPLAY "LIT-CALLED"
           END-CALL
           CALL WS-NAME
               ON EXCEPTION DISPLAY "ID-NOT-FOUND"
               NOT ON EXCEPTION DISPLAY "ID-CALLED"
           END-CALL
           DISPLAY "END"
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CNC85S.
       PROCEDURE DIVISION.
       SUB-PARA.
           DISPLAY "SUB-RAN"
           EXIT PROGRAM.
       END PROGRAM L1CNC85S.
       END PROGRAM L1CNC85.
      *>--- test
      *> id: l1c30_standard2_is_irv
      *> rules: [DOC-A.1-182]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.7.4 GR7c — STANDARD-2 references the 646 IRV
      *> THE RULE (Annex A.1 item 182, documented choice):
      *>   cite.py --check 12.3.7.4 "When the STANDARD-2 phrase is
      *>     specified, the referenced coded character set shall be as
      *>     specified in ISO/IEC 646; the implementor shall specify
      *>     whether the International Reference Version or a national
      *>     version is referenced" -> OK §2023:12.3.7.4 GR7  (GR7 c))
      *>   cite.py --check 12.3.7.4 "the value of figurative constant
      *>     symbolic-character-1 is the representation of the coded
      *>     character at ordinal position integer-1"
      *>     -> OK §2023:12.3.7.4 GR11  (GR11 b), the IN arm)
      *> DOCUMENTED CHOICE (docs/CONFORMANCE.md DOC-A.1-182): STANDARD-2
      *> ALWAYS references the ISO/IEC 646 International Reference
      *> Version, never a national version; its 128 characters are
      *> U+0000..U+007F, ordinal n = U+(n-1).
      *> The observation reads, through SYMBOLIC CHARACTERS ... IN S2,
      *> exactly the twelve code positions ISO/IEC 646 leaves to
      *> national versions (X"23" X"24" X"40" X"5B"-X"5E" X"60"
      *> X"7B"-X"7E"). A national-version choice prints different
      *> characters there (e.g. German DIN 66003 has a section sign at
      *> X"40" and umlauts at X"5B"-X"5D" and X"7B"-X"7D"; the UK
      *> version a pound sign at X"23"), so this line pins the IRV.
      *> ISO/IEC 646 is an UNDATED normative reference (clause 2), so
      *> its latest edition (1991) applies: that IRV has "$" at X"24".
      *> DERIVATION (ordinal = code + 1; IRV characters):
      *>   36 #  37 $  65 @  92 [  93 \  94 ]  95 ^  97 `  124 {
      *>   125 |  126 }  127 ~   -> IRV=[#$@[\]^`{|}~]
      *> Two controls read the invariant positions the same way:
      *>   66 -> "A", 98 -> "a"  -> INV=[Aa]
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30K.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET S2 IS STANDARD-2
           SYMBOLIC CHARACTERS
               V23 V24 V40 V5B V5C V5D V5E V60 V7B V7C V7D V7E
               ARE 36 37 65 92 93 94 95 97 124 125 126 127
               I41 I61 ARE 66 98
               IN S2.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "IRV=[" V23 V24 V40 V5B V5C V5D V5E V60
                   V7B V7C V7D V7E "]".
           DISPLAY "INV=[" I41 I61 "]".
           EXIT PROGRAM.
       END PROGRAM L1C30K.
      *>--- test
      *> id: l1c30_literal_alphabet_unspecified_ordinals
      *> rules: [DOC-A.1-186, GR-12.3.7.4-7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> ISO §2023:12.3.7.4 GR7k.4 — ordinals of unspecified characters
      *> THE RULE (Annex A.1 item 186, documented scheme):
      *>   cite.py --check 12.3.7.4 "the implementor defines the ordinal
      *>     number within the character code set being specified for
      *>     each character within the native character set that is not
      *>     specified by the literal-1 phrase" -> OK §2023:12.3.7.4 GR7 2.
      *>     (cite.py mislabels the list item, PB1554: it is GR7 k) 4.)
      *>   cite.py --check 12.3.7.4 "the value of figurative constant
      *>     symbolic-character-1 is the representation of the coded
      *>     character at ordinal position integer-1"
      *>     -> OK §2023:12.3.7.4 GR11  (GR11 b), read with and without IN)
      *> DOCUMENTED SCHEME (docs/CONFORMANCE.md DOC-A.1-186): a
      *> character's ordinal is its collating position counting from 1;
      *> the n specified positions come first (an ALSO group is ONE
      *> position named by its first character), then the unspecified
      *> characters take n+1, n+2, ... in ascending native code order,
      *> skipping every specified character. Native ordinals: code + 1
      *> (DOC-A.1-8).
      *> AL IS "Z" "Y" ALSO "W" "X": n = 3 (Z; Y ALSO W; X).
      *> DERIVATION of every .out line:
      *>   ordinals 1 2 3 = Z Y X                          -> [ZYX...
      *>   70: the 67th unspecified character; codes 0..65 (66 chars)
      *>       precede "B" (U+0042) and none is specified -> "B"
      *>   90: codes 0..85 precede "V" (U+0056), none specified, so V
      *>       is the 87th unspecified character, 3+87 = 90 -> "V"
      *>   97: codes 0..96 hold 97 characters of which W X Y Z are
      *>       specified: 93 precede "a", so a is 94th, 3+94 -> "a"
      *>                                        -> SPEC=[ZYXBVa]
      *>   4 and 5: the 1st and 2nd unspecified characters, U+0000 and
      *>   U+0001 = native ordinals 1 and 2 (NUL/SOH below, no IN):
      *>                                        -> S4-IS-U0000=Y
      *>                                        -> S5-IS-U0001=Y
      *> Other plausible schemes print differently: keeping native
      *> ordinals gives 70 -> "E" and 4 -> U+0003; giving the ALSO
      *> character W its own ordinal gives 3 -> "W".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C30L.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           ALPHABET AL IS "Z" "Y" ALSO "W" "X"
           SYMBOLIC CHARACTERS S1 S2 S3 S4 S5 S70 S90 S97
               ARE 1 2 3 4 5 70 90 97 IN AL
           SYMBOLIC CHARACTERS NUL SOH ARE 1 2.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "SPEC=[" S1 S2 S3 S70 S90 S97 "]".
           IF S4 = NUL
               DISPLAY "S4-IS-U0000=Y"
           ELSE
               DISPLAY "S4-IS-U0000=N".
           IF S5 = SOH
               DISPLAY "S5-IS-U0001=Y"
           ELSE
               DISPLAY "S5-IS-U0001=N".
           EXIT PROGRAM.
       END PROGRAM L1C30L.
      *>--- test
      *> id: l1c32_system_name_formation
      *> rules: [DOC-A.1-198]
      *> accept: [85]
      *>---
      *> ISO §2023:A.1 198) / §2023:8.3.2.3.1 — documented system-name formation (DOC-A.1-198)
      *>
      *> THE RULE. §2023:8.3.2.3.1: "A system-name is used to communicate with the operating
      *> environment. The implementor may define rules for the formation of a system-name
      *> that add restrictions to the rules for formation of a COBOL word." A computer-name
      *> is one of the listed system-names.
      *>   cite.py: OK  §2023:8.3.2.3.1   (General)
      *>   cite.py: OK  §2023:8.3.2.3.1   (General)  [— computer-name]
      *>   cite.py: OK  §2023:A.1 198)  (Implementor-defined language element list)
      *> §2023:8.3.2.1: a COBOL word is letters, digits, hyphen (and underscore), and "The
      *> hyphen or underscore shall not appear as the first or last character in such
      *> words."  cite.py: OK  §2023:8.3.2.1   (General)
      *> The "at least one basic letter" requirement binds USER-DEFINED words only:
      *>   cite.py: OK  §2023:8.3.2.2 3)  (User-defined words)  [the sentence after list item
      *>            3); cite.py may mislabel list items - PB1554]
      *>
      *> THE DOCUMENTED CHOICE. docs/CONFORMANCE.md#DOC-A.1-198: "Provided - one
      *> restriction": a system-name shall not consist of digits only (then it is an
      *> integer literal; see the companion negative l1c32-system-name-all-digits), and
      *> "Unlike a user-defined word, a system-name need not contain a letter otherwise:
      *> `123ABC`, `MY_BOX-9` and `1-2` are all accepted as computer-names."
      *>
      *> This program pins the PERMISSIVE half: `1-2` (no letter at all) and `123ABC`
      *> (leading digits) are legal computer-names. An implementation applying the
      *> user-defined-word letter rule to system-names rejects `1-2`.
      *> DERIVATION: the program compiles and runs; its one line is
      *>   SYSTEM-NAMES ACCEPTED
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C32H.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. 1-2.
       OBJECT-COMPUTER. 123ABC.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SYSTEM-NAMES ACCEPTED".
           EXIT PROGRAM.
       END PROGRAM L1C32H.
      *>--- test
      *> id: pb592_binary_usage_range_bounds
      *> rules: [DOC-A.1-206]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO 13.18.60.4 GR12 - the BINARY-CHAR / BINARY-SHORT /
      *> BINARY-LONG / BINARY-DOUBLE minimum ranges, and the Annex A.1
      *> item 206 determination: this implementation DOES "allow a
      *> wider range" than the minimum, by exactly one value per
      *> SIGNED usage.  Witness for the docs/CONFORMANCE.md section 7
      *> row DOC-A.1-206 (kb/Work PB592; owner decision Q30,
      *> 2026-09-09).
      *>
      *> It lives in the 2002 corpus because that is the edition that
      *> INTRODUCES the four usages (constructs.json
      *> usage-binary-char-family-2002, introducedIn 2002; below 2002
      *> the introduction gate COBOL0900 names the edition, which
      *> the version matrix already drives).  The band itself has no
      *> edition input at all - it is PicInfo.StorageWidth plus
      *> PicInfo.Truncation - so pinning it at the introducing edition
      *> pins it at 2014 and 2023 too.
      *>
      *> GR12 (cite.py --check 13.18.60.4 OK): "The minimum range
      *> requirements for each of these usages are shown below.  Any
      *> integer value of n within the specified range shall be
      *> expressible in the given usage.  The implementor may allow a
      *> wider range.  However, for signed items, any number that may
      *> be expressed as BINARY-CHAR shall also be expressible as
      *> BINARY-SHORT, ... as BINARY-LONG, ... as BINARY-DOUBLE."
      *>
      *> THE PRINTED TABLE IS ASYMMETRIC AND THAT ASYMMETRY IS THE
      *> WHOLE RULE.  Re-rendered from the canonical PDF for this
      *> landing (scripts/render-spec-page.py, PDF page 537 = printed
      *> page 507): every SIGNED row reads "-128 [-2**7]  < n <  128
      *> [2**7]" - a STRICT less-than on BOTH sides - while every
      *> UNSIGNED row reads "0  <= n <  256 [2**8]".  So the band a
      *> conforming processor MUST express is
      *>     BINARY-CHAR   SIGNED   -127 .. +127
      *>     BINARY-SHORT  SIGNED   -32767 .. +32767
      *>     BINARY-LONG   SIGNED   -(2**31-1) .. +(2**31-1)
      *>     BINARY-DOUBLE SIGNED   -(2**63-1) .. +(2**63-1)
      *>     each UNSIGNED          0 .. 255 / 65535 / 2**32-1 /
      *>                            2**64-1
      *> and -2**(w-1) is OUTSIDE every signed one.  The exclusion is
      *> deliberate - it lets a sign-magnitude or ones' complement
      *> machine conform - and 15.58.4's NOTE says so from inside the
      *> standard: "BINARY-CHAR SIGNED | -128 (assuming an 8-bit
      *> twos-complement representation)".
      *>
      *> THE DETERMINATION THIS FILE PINS.  WiseOwl COBOL provides the
      *> NATIVE TWO'S-COMPLEMENT band of each usage's byte width:
      *>     BINARY-CHAR   SIGNED   -128 .. +127
      *>     BINARY-CHAR   UNSIGNED 0 .. 255
      *>     BINARY-SHORT  SIGNED   -32768 .. +32767
      *>     BINARY-SHORT  UNSIGNED 0 .. 65535
      *>     BINARY-LONG   SIGNED   -2147483648 .. +2147483647
      *>     BINARY-LONG   UNSIGNED 0 .. 4294967295
      *>     BINARY-DOUBLE SIGNED   -9223372036854775808 ..
      *>                            +9223372036854775807
      *>     BINARY-DOUBLE UNSIGNED 0 .. 18446744073709551615
      *> Each SIGNED usage therefore expresses exactly ONE value
      *> beyond the GR12 minimum, -2**(w-1); the four UNSIGNED usages
      *> are exactly the minimum.  The band is written down ONCE, as
      *> the byte width per usage (PicInfo.StorageWidth) under the
      *> BinaryCapacity discipline (PicInfo.Truncation), and read by
      *> the runtime store bound (CobolNum.InBinaryRange /
      *> CobolNum.TryStoreU) and by the compile-time HIGHEST/LOWEST-
      *> ALGEBRAIC fold (IntrinsicBinder.BindAlgebraicFold), which
      *> AlgebraicFoldContainerAgreementTests holds in agreement.
      *>
      *> Part A - what GR12 REQUIRES: both endpoints of all EIGHT
      *> minimum bands round-trip.  The unsigned bands are CLOSED at 0
      *> ("0 <= n < 2**w"), so 0 is a required value and is measured
      *> rather than assumed.
      *> Part B - GR12's nesting sentence, at BOTH extremes of each
      *> narrower SIGNED usage, read off the usage itself through
      *> FUNCTION LOWEST-ALGEBRAIC (15.58.1 - "the lowest algebraic
      *> value that may be represented in argument-1") and FUNCTION
      *> HIGHEST-ALGEBRAIC (15.43.1 - "the greatest algebraic value
      *> that may be represented in argument-1"), so the leg stays
      *> correct whatever range the implementor provides.  The wider
      *> signed band is what puts this leg at risk: -2**(w-1) is
      *> exactly the value GR12's minimum does not carry.
      *> Part C - the A.1 item 206 measurement: both edges of all
      *> EIGHT provided bands, and one step beyond each.  IN-RANGE
      *> means the store completed; OUT-OF-RANGE means 14.7.5 raised
      *> the size error condition, whose case 3 is "if, after radix
      *> point alignment and any applicable rounding specifications,
      *> the result of an arithmetic statement is further from zero
      *> than permitted for the associated resultant data item" and
      *> whose GR2 states the same test as a MAGNITUDE one - "If the
      *> absolute value of the result of the arithmetic operation
      *> exceeds the maximum value allowed for any resultant
      *> identifier, the content of that resultant identifier is not
      *> changed" - so an ON SIZE ERROR firing IS the statement "this
      *> value is not expressible in this usage".
      *>
      *> THE FOUR UNSIGNED -1 LEGS REPORT WHICH VALUE LANDED, not
      *> merely IN-RANGE.  |-1| does not exceed any unsigned maximum,
      *> so 14.7.5 GR2's absolute-value test does not fire and the
      *> store completes; 14.9.8.4 GR2 then hands the value to 14.6.8
      *> for transfer into an item that has no sign position, and
      *> 14.9.25.4 GR6 d)2.b states the disposition in terms: "When an
      *> unsigned numeric item is the receiving item, the absolute
      *> value of the sending value is used, and no operational sign
      *> is generated for the receiving item".  "IN-RANGE" alone would
      *> not say what a negative sent to an unsigned container becomes.
      *>
      *> Every leg stores THROUGH a data item (WS-N), never a literal
      *> straight into the receiver, so no leg can pass by constant
      *> folding.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1BRB01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
      *> SIGNED is the bare form (GR12); UNSIGNED must be written.
       01 BCS   USAGE BINARY-CHAR.
       01 BCU   USAGE BINARY-CHAR UNSIGNED.
       01 BSS   USAGE BINARY-SHORT.
       01 BSU   USAGE BINARY-SHORT UNSIGNED.
       01 BLS   USAGE BINARY-LONG.
       01 BLU   USAGE BINARY-LONG UNSIGNED.
       01 BDS   USAGE BINARY-DOUBLE.
       01 BDU   USAGE BINARY-DOUBLE UNSIGNED.
       01 WS-N  PIC S9(21) SIGN IS LEADING SEPARATE.
       PROCEDURE DIVISION.
       MAIN-PARA.
      *> Part A - the GR12 minimum band round-trips (REQUIRED).
           MOVE -127 TO WS-N
           MOVE WS-N TO BCS
           IF BCS = WS-N DISPLAY "CHAR-S-LO=OK"
           ELSE DISPLAY "CHAR-S-LO=BAD" END-IF
           MOVE 127 TO WS-N
           MOVE WS-N TO BCS
           IF BCS = WS-N DISPLAY "CHAR-S-HI=OK"
           ELSE DISPLAY "CHAR-S-HI=BAD" END-IF
           MOVE 0 TO WS-N
           MOVE WS-N TO BCU
           IF BCU = WS-N DISPLAY "CHAR-U-LO=OK"
           ELSE DISPLAY "CHAR-U-LO=BAD" END-IF
           MOVE 255 TO WS-N
           MOVE WS-N TO BCU
           IF BCU = WS-N DISPLAY "CHAR-U-HI=OK"
           ELSE DISPLAY "CHAR-U-HI=BAD" END-IF
           MOVE -32767 TO WS-N
           MOVE WS-N TO BSS
           IF BSS = WS-N DISPLAY "SHORT-S-LO=OK"
           ELSE DISPLAY "SHORT-S-LO=BAD" END-IF
           MOVE 32767 TO WS-N
           MOVE WS-N TO BSS
           IF BSS = WS-N DISPLAY "SHORT-S-HI=OK"
           ELSE DISPLAY "SHORT-S-HI=BAD" END-IF
           MOVE 0 TO WS-N
           MOVE WS-N TO BSU
           IF BSU = WS-N DISPLAY "SHORT-U-LO=OK"
           ELSE DISPLAY "SHORT-U-LO=BAD" END-IF
           MOVE 65535 TO WS-N
           MOVE WS-N TO BSU
           IF BSU = WS-N DISPLAY "SHORT-U-HI=OK"
           ELSE DISPLAY "SHORT-U-HI=BAD" END-IF
           MOVE -2147483647 TO WS-N
           MOVE WS-N TO BLS
           IF BLS = WS-N DISPLAY "LONG-S-LO=OK"
           ELSE DISPLAY "LONG-S-LO=BAD" END-IF
           MOVE 2147483647 TO WS-N
           MOVE WS-N TO BLS
           IF BLS = WS-N DISPLAY "LONG-S-HI=OK"
           ELSE DISPLAY "LONG-S-HI=BAD" END-IF
           MOVE 0 TO WS-N
           MOVE WS-N TO BLU
           IF BLU = WS-N DISPLAY "LONG-U-LO=OK"
           ELSE DISPLAY "LONG-U-LO=BAD" END-IF
           MOVE 4294967295 TO WS-N
           MOVE WS-N TO BLU
           IF BLU = WS-N DISPLAY "LONG-U-HI=OK"
           ELSE DISPLAY "LONG-U-HI=BAD" END-IF
           MOVE -9223372036854775807 TO WS-N
           MOVE WS-N TO BDS
           IF BDS = WS-N DISPLAY "DOUBLE-S-LO=OK"
           ELSE DISPLAY "DOUBLE-S-LO=BAD" END-IF
           MOVE 9223372036854775807 TO WS-N
           MOVE WS-N TO BDS
           IF BDS = WS-N DISPLAY "DOUBLE-S-HI=OK"
           ELSE DISPLAY "DOUBLE-S-HI=BAD" END-IF
           MOVE 0 TO WS-N
           MOVE WS-N TO BDU
           IF BDU = WS-N DISPLAY "DOUBLE-U-LO=OK"
           ELSE DISPLAY "DOUBLE-U-LO=BAD" END-IF
           MOVE 18446744073709551615 TO WS-N
           MOVE WS-N TO BDU
           IF BDU = WS-N DISPLAY "DOUBLE-U-HI=OK"
           ELSE DISPLAY "DOUBLE-U-HI=BAD" END-IF
      *> Part B - GR12's nesting sentence, at BOTH extremes of each
      *> narrower signed usage.
           MOVE FUNCTION LOWEST-ALGEBRAIC(BCS) TO WS-N
           MOVE WS-N TO BSS
           IF BSS = WS-N DISPLAY "NEST-CHAR-SHORT-LO=OK"
           ELSE DISPLAY "NEST-CHAR-SHORT-LO=BAD" END-IF
           MOVE FUNCTION HIGHEST-ALGEBRAIC(BCS) TO WS-N
           MOVE WS-N TO BSS
           IF BSS = WS-N DISPLAY "NEST-CHAR-SHORT-HI=OK"
           ELSE DISPLAY "NEST-CHAR-SHORT-HI=BAD" END-IF
           MOVE FUNCTION LOWEST-ALGEBRAIC(BSS) TO WS-N
           MOVE WS-N TO BLS
           IF BLS = WS-N DISPLAY "NEST-SHORT-LONG-LO=OK"
           ELSE DISPLAY "NEST-SHORT-LONG-LO=BAD" END-IF
           MOVE FUNCTION HIGHEST-ALGEBRAIC(BSS) TO WS-N
           MOVE WS-N TO BLS
           IF BLS = WS-N DISPLAY "NEST-SHORT-LONG-HI=OK"
           ELSE DISPLAY "NEST-SHORT-LONG-HI=BAD" END-IF
           MOVE FUNCTION LOWEST-ALGEBRAIC(BLS) TO WS-N
           MOVE WS-N TO BDS
           IF BDS = WS-N DISPLAY "NEST-LONG-DOUBLE-LO=OK"
           ELSE DISPLAY "NEST-LONG-DOUBLE-LO=BAD" END-IF
           MOVE FUNCTION HIGHEST-ALGEBRAIC(BLS) TO WS-N
           MOVE WS-N TO BDS
           IF BDS = WS-N DISPLAY "NEST-LONG-DOUBLE-HI=OK"
           ELSE DISPLAY "NEST-LONG-DOUBLE-HI=BAD" END-IF
      *> Part C - the Annex A.1 item 206 measurement, BOTH edges of
      *> all EIGHT provided bands and one step beyond each.  M<v> is
      *> the value -v and P<v> is +v.
           MOVE -128 TO WS-N
           COMPUTE BCS = WS-N
             ON SIZE ERROR DISPLAY "CHAR-S-M128=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "CHAR-S-M128=IN-RANGE"
           END-COMPUTE
           MOVE -129 TO WS-N
           COMPUTE BCS = WS-N
             ON SIZE ERROR DISPLAY "CHAR-S-M129=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "CHAR-S-M129=IN-RANGE"
           END-COMPUTE
           MOVE 128 TO WS-N
           COMPUTE BCS = WS-N
             ON SIZE ERROR DISPLAY "CHAR-S-P128=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "CHAR-S-P128=IN-RANGE"
           END-COMPUTE
           MOVE -1 TO WS-N
           COMPUTE BCU = WS-N
             ON SIZE ERROR DISPLAY "CHAR-U-M1=OUT-OF-RANGE"
             NOT ON SIZE ERROR
               IF BCU = 1
                 DISPLAY "CHAR-U-M1=IN-RANGE-ABS"
               ELSE
                 DISPLAY "CHAR-U-M1=IN-RANGE-OTHER"
               END-IF
           END-COMPUTE
           MOVE 256 TO WS-N
           COMPUTE BCU = WS-N
             ON SIZE ERROR DISPLAY "CHAR-U-P256=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "CHAR-U-P256=IN-RANGE"
           END-COMPUTE
           MOVE -32768 TO WS-N
           COMPUTE BSS = WS-N
             ON SIZE ERROR DISPLAY "SHORT-S-M32768=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "SHORT-S-M32768=IN-RANGE"
           END-COMPUTE
           MOVE -32769 TO WS-N
           COMPUTE BSS = WS-N
             ON SIZE ERROR DISPLAY "SHORT-S-M32769=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "SHORT-S-M32769=IN-RANGE"
           END-COMPUTE
           MOVE 32768 TO WS-N
           COMPUTE BSS = WS-N
             ON SIZE ERROR DISPLAY "SHORT-S-P32768=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "SHORT-S-P32768=IN-RANGE"
           END-COMPUTE
           MOVE -1 TO WS-N
           COMPUTE BSU = WS-N
             ON SIZE ERROR DISPLAY "SHORT-U-M1=OUT-OF-RANGE"
             NOT ON SIZE ERROR
               IF BSU = 1
                 DISPLAY "SHORT-U-M1=IN-RANGE-ABS"
               ELSE
                 DISPLAY "SHORT-U-M1=IN-RANGE-OTHER"
               END-IF
           END-COMPUTE
           MOVE 65536 TO WS-N
           COMPUTE BSU = WS-N
             ON SIZE ERROR DISPLAY "SHORT-U-P65536=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "SHORT-U-P65536=IN-RANGE"
           END-COMPUTE
           MOVE -2147483648 TO WS-N
           COMPUTE BLS = WS-N
             ON SIZE ERROR DISPLAY "LONG-S-M2E31=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "LONG-S-M2E31=IN-RANGE"
           END-COMPUTE
           MOVE -2147483649 TO WS-N
           COMPUTE BLS = WS-N
             ON SIZE ERROR DISPLAY "LONG-S-M2E31M1=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "LONG-S-M2E31M1=IN-RANGE"
           END-COMPUTE
           MOVE 2147483648 TO WS-N
           COMPUTE BLS = WS-N
             ON SIZE ERROR DISPLAY "LONG-S-P2E31=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "LONG-S-P2E31=IN-RANGE"
           END-COMPUTE
           MOVE -1 TO WS-N
           COMPUTE BLU = WS-N
             ON SIZE ERROR DISPLAY "LONG-U-M1=OUT-OF-RANGE"
             NOT ON SIZE ERROR
               IF BLU = 1
                 DISPLAY "LONG-U-M1=IN-RANGE-ABS"
               ELSE
                 DISPLAY "LONG-U-M1=IN-RANGE-OTHER"
               END-IF
           END-COMPUTE
           MOVE 4294967296 TO WS-N
           COMPUTE BLU = WS-N
             ON SIZE ERROR DISPLAY "LONG-U-P2E32=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "LONG-U-P2E32=IN-RANGE"
           END-COMPUTE
           MOVE -9223372036854775808 TO WS-N
           COMPUTE BDS = WS-N
             ON SIZE ERROR DISPLAY "DOUBLE-S-M2E63=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "DOUBLE-S-M2E63=IN-RANGE"
           END-COMPUTE
           MOVE -9223372036854775809 TO WS-N
           COMPUTE BDS = WS-N
             ON SIZE ERROR DISPLAY "DOUBLE-S-M2E63M1=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "DOUBLE-S-M2E63M1=IN-RANGE"
           END-COMPUTE
           MOVE 9223372036854775808 TO WS-N
           COMPUTE BDS = WS-N
             ON SIZE ERROR DISPLAY "DOUBLE-S-P2E63=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "DOUBLE-S-P2E63=IN-RANGE"
           END-COMPUTE
           MOVE -1 TO WS-N
           COMPUTE BDU = WS-N
             ON SIZE ERROR DISPLAY "DOUBLE-U-M1=OUT-OF-RANGE"
             NOT ON SIZE ERROR
               IF BDU = 1
                 DISPLAY "DOUBLE-U-M1=IN-RANGE-ABS"
               ELSE
                 DISPLAY "DOUBLE-U-M1=IN-RANGE-OTHER"
               END-IF
           END-COMPUTE
           MOVE 18446744073709551616 TO WS-N
           COMPUTE BDU = WS-N
             ON SIZE ERROR DISPLAY "DOUBLE-U-P2E64=OUT-OF-RANGE"
             NOT ON SIZE ERROR DISPLAY "DOUBLE-U-P2E64=IN-RANGE"
           END-COMPUTE
           GOBACK.
       END PROGRAM L1BRB01.
      *>--- test
      *> id: stepd_mixed_usage_redefines
      *> rules: [DOC-A.1-208]
      *> accept: [2023]
      *> portable: unverified
      *>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STEPDMIX.
      *> THE STEP D ARM-1 DISSOLUTION (kb/Work PB164's LAST HALF) - A
      *> MIXED-USAGE REDEFINES CLASS IS AN ORDINARY TIER-B BYTE-WINDOW
      *> CLASS: EVERY LEAF OCCUPIES ITS PINNED NumericByteForm BYTES
      *> (13.18.44.4 GR1 - STORAGE ASSOCIATION AT THE BIT OVER "THE
      *> NUMBER OF BITS REQUIRED"; GR2 - ANY ENTRY'S NAME REFERENCES
      *> THAT STORAGE; THE ITEM 205/207/208/211 DETERMINATIONS). THE
      *> WINDOW BYTES ARE READ THROUGH THE REDEFINED X VIEW WITH
      *> FUNCTION ORD (15.70; NEVER A SELF-INVERSE ROUND TRIP; A BYTE
      *> FF IS THE CHARACTER U+FFFF, THE NATIVE HIGH-VALUE, SO ITS ORD
      *> IS 65536 - kb/Work R52 + PB1759, THE STORAGE-BYTE LAW): THE
      *> FULL-CONTAINER COMP-5 (FF FF), THE IEEE COMP-1 (3F C0 00 00),
      *> THE R40 INDEX OCCURRENCE (BYTE 14 = 03), THE UNSIGNED-WIDE
      *> 9(10) COMP-5 (BYTE 18 = 01 FOR 2^32). THE WRITE-THROUGH LEG
      *> THEN PUTS "AB" THROUGH THE VIEW: THE COMP-5 MEMBER DECODES
      *> 16706 (0x4142) - DISPLAYED AS ITS R13 PICTURE-DIGIT IMAGE
      *> (6706, THE MOD-10^4 OWNER DECISION - IDENTICAL TO A NATIVE
      *> COMP-5), WHILE THE MOVE PATH (14.9.25.4 GR6d) CARRIES THE
      *> FULL VALUE INTO A 9(5) RECEIVER. ONE STORAGE, TWO
      *> DESCRIPTIONS, AND THE WINDOWED MEMBER BEHAVES EXACTLY AS
      *> ITS NATIVE TWIN WOULD.
      *>
      *> THE STEP D REVIEW WAVE ADDED THE FOUR EMIT LANES THE FIRST
      *> PASS LEFT UNOBSERVED, EACH AGAINST A NATIVE CONTROL - THE
      *> POINT IS ALWAYS THAT THE TWO PRINT THE SAME TEXT, BECAUSE
      *> 13.18.44.4 GR1 GIVES THEM ONE STORAGE AND 14.9.11.4 GR1
      *> LEAVES ONLY THE *FORM* OF THE TEXT TO THE IMPLEMENTOR:
      *>   WF/NF  DISPLAY OF A WINDOWED FLOAT. IT PRINTED THE RAW IEEE
      *>          BYTES (3F C0 00 00) INSTEAD OF 1.5 - A SILENT WRONG
      *>          ANSWER, BECAUSE THE DECODE LANE EXCLUDED IsFloat.
      *>   CV     FUNCTION CONVERT SOURCE-FORMAT ANY (15.19.3 r7 -
      *>          "argument-1 shall be of any usage ... It is not
      *>          necessary for the contents to be valid according to
      *>          the usage"), THE ITEM'S STORAGE BITS AS HEX. THE
      *>          WINDOWED ARM WAS A BACKEND CS1503.
      *>   UW/UB  A 16-BYTE UNSIGNED COMP-5 WINDOW OF ALL X"FF" =
      *>          2^128-1. ITS 31-DIGIT PICTURE IMAGE IS
      *>          6920938463463374607431768211455; A SIGNED DECODE
      *>          PRINTED ...0001 INSTEAD. UB THEN RE-ENCODES IT AND
      *>          READS THE BYTES BACK: THE ROUND TRIP MUST BE EXACT
      *>          (IT CAME BACK 00..01 - THE UNSIGNED CARRIER WAS
      *>          TAKING 14.9.25.4 GR6b'S ABSOLUTE VALUE OF A
      *>          REINTERPRETED BIT PATTERN).
      *>   IZ     INITIALIZE INTO THE WINDOW (14.9.20 GR4'S IMPLICIT
      *>          MOVE). THE FLOAT LEG SPLICED A float INTO A string
      *>          WINDOW - ANOTHER CS1503.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-T.
          05 WS-E PIC X OCCURS 9 INDEXED BY IX.
       01 G.
          05 G-C5 PIC 9(4) COMP-5.
          05 G-F  USAGE COMP-1.
          05 G-IX USAGE INDEX.
          05 G-W  PIC 9(10) COMP-5.
       01 R REDEFINES G PIC X(22).
       01 WS-V5 PIC 9(5).
      *> THE NATIVE CONTROLS - SAME DESCRIPTIONS, NO REDEFINES.
       01 N-F  USAGE COMP-1.
       01 WS-H  PIC X(8).
       01 WS-H2 PIC X(8).
      *> THE 16-BYTE UNSIGNED PAIR: ONE WINDOW TO SET, ONE TO RE-ENCODE
      *> INTO, SO THE BYTES CAN BE READ BACK THROUGH ITS OWN X VIEW.
       01 GU.
          05 GU-W  PIC 9(31) COMP-5.
       01 RU REDEFINES GU PIC X(16).
       01 GU2.
          05 GU2-W PIC 9(31) COMP-5.
       01 RU2 REDEFINES GU2 PIC X(16).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 65535 TO G-C5
           MOVE 1.5 TO G-F
           SET IX TO 3
           SET G-IX TO IX
           MOVE 4294967296 TO G-W
           DISPLAY FUNCTION ORD(R(1:1)) " " FUNCTION ORD(R(2:1)) " "
               FUNCTION ORD(R(3:1)) " " FUNCTION ORD(R(14:1)) " "
               FUNCTION ORD(R(18:1))
           MOVE "AB" TO R(1:2)
           DISPLAY G-C5
           MOVE G-C5 TO WS-V5
           DISPLAY WS-V5
      *> WF/NF - THE WINDOWED FLOAT AND ITS NATIVE TWIN.
           MOVE 1.5 TO N-F
           DISPLAY "WF=[" G-F "] NF=[" N-F "]"
      *> CV - CONVERT ANY OVER BOTH, THE SAME IEEE STORAGE BITS.
           MOVE FUNCTION CONVERT(G-F ANY ANUM HEX) TO WS-H
           MOVE FUNCTION CONVERT(N-F ANY ANUM HEX) TO WS-H2
           DISPLAY "CV=[" WS-H "][" WS-H2 "]"
      *> UW/UB - THE 16-BYTE UNSIGNED WINDOW, READ THEN ROUND-TRIPPED.
           MOVE ALL X"FF" TO RU
           DISPLAY "UW=[" GU-W "]"
           MOVE GU-W TO GU2-W
           DISPLAY "UB=" FUNCTION ORD(RU2(1:1)) " "
               FUNCTION ORD(RU2(8:1)) " " FUNCTION ORD(RU2(16:1))
      *> IZ - INITIALIZE THROUGH THE WINDOW (LAST: IT CLEARS G).
           INITIALIZE G
           DISPLAY "IZ=[" G-C5 "][" G-F "][" G-W "]"
           GOBACK.
       END PROGRAM STEPDMIX.
      *>--- test
      *> id: l1c02_char_locale_tie
      *> rules: [DOC-A.1-21]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:A.1 item 21 (§2023:15.15.4 RV2) — CHAR under an alphanumeric
      *> LOCALE sequence returns the documented member of a tied rank.
      *> The alphanumeric twin of 2002/l1_char_national_locale_tie.
      *> Rule (§2023:15.15.4 RV2): "If more than one character has the same
      *> position in the alphanumeric program collating sequence, the
      *> character returned is the first character defined for that
      *> character position. If the order of multiple characters
      *> having the same position is undefined, the implementor shall
      *> define which of those multiple characters is returned; for a
      *> given implementation, collating sequence, and ordinal
      *> position, every invocation of the CHAR function shall return
      *> the same character."
      *> cite.py OK lines:
      *>  OK §2023:A.1 21) CHAR function (which one of the multiple
      *>     characters is returned). This item is required.
      *>  OK §2023:15.15.4 RV2 If the order of multiple characters having the
      *>     same position is undefined, the implementor shall define
      *>     which of those multiple characters is returned
      *>  OK §2023:15.15.4 RV2 every invocation of the CHAR function shall
      *>     return the same character.
      *>  OK §2023:12.3.7.4 GR7 When the LOCALE phrase is specified, the
      *>     collating sequence identified is defined by the locale
      *>     referenced by locale-name-2 when specified, otherwise by
      *>     the locale that is current
      *>  OK §2023:15.70.1 The ORD function returns an integer value that is
      *>     the ordinal position of argument-1 in the program
      *>     collating sequence.
      *> Documented determination (docs/CONFORMANCE.md DOC-A.1-21,
      *> branch 2): "an ALPHABET ... IS LOCALE sequence is an
      *> algorithm, not a written order ... WiseOwl COBOL returns the
      *> LOWEST-CODED member of that rank ... X"00", X"01" and X"1F"
      *> all share ordinal 1 of a locale sequence, and FUNCTION
      *> CHAR(1) is X"00"."
      *> Derivation:
      *>  O00/O01/O1F: the three control characters are ignorable in
      *>    a locale collation, so they share the lowest rank; ORD
      *>    gives that rank's ordinal, 1 (§2023:15.70.1)  -> 001 each. This
      *>    shows the tie (r2's undefined-order branch) is reached.
      *>  C1: CHAR(1) is the documented lowest-coded member X"00";
      *>    its code is read through a BINARY-CHAR UNSIGNED redefinition
      *>    (1 byte, unsigned binary - CONFORMANCE.md DOC-A.1-207), so
      *>    the code value is 0                       -> C1=000.
      *>    Returning X"01" or X"1F" (another member) gives 001 / 031.
      *>  C2: r2's last sentence - the same invocation again returns
      *>    the same character                        -> C2=000.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C02G.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC-BOX
           PROGRAM COLLATING SEQUENCE IS LOC.
       SPECIAL-NAMES.
           ALPHABET LOC IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-CH   PIC X.
       01 W-CODE REDEFINES W-CH USAGE BINARY-CHAR UNSIGNED.
       01 W-ORD  PIC 999.
       01 W-OUT  PIC 999.
       PROCEDURE DIVISION.
       MAIN.
           COMPUTE W-ORD = FUNCTION ORD(X"00")
           DISPLAY "O00=" W-ORD
           COMPUTE W-ORD = FUNCTION ORD(X"01")
           DISPLAY "O01=" W-ORD
           COMPUTE W-ORD = FUNCTION ORD(X"1F")
           DISPLAY "O1F=" W-ORD
           MOVE FUNCTION CHAR(1) TO W-CH
           MOVE W-CODE TO W-OUT
           DISPLAY "C1=" W-OUT
           MOVE "Z" TO W-CH
           MOVE FUNCTION CHAR(1) TO W-CH
           MOVE W-CODE TO W-OUT
           DISPLAY "C2=" W-OUT
           GOBACK.
       END PROGRAM L1C02G.
      *>--- test
      *> id: l1_char_national_locale_tie
      *> rules: [DOC-A.1-22]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> DEFECT REPRO for Annex A.1 item 22, NOT a golden to enable
      *> until docs/CONFORMANCE.md row 22 states the determination it
      *> measures.
      *> 15.16.4 r2 has TWO branches and item 22 is the SECOND one: "If
      *> more than one character has the same position in the national
      *> program collating sequence, the character returned is the first
      *> character defined for that character position. If the order of
      *> multiple characters having the same position is UNDEFINED, the
      *> implementor shall define which of those multiple characters is
      *> returned; for a given implementation, collating sequence, and
      *> ordinal position, every invocation of the CHAR-NATIONAL
      *> function shall return the same character."
      *> Item 22's own title is that second sentence verbatim - "which
      *> one of the multiple characters is returned". Sentence ONE is
      *> decided BY THE STANDARD, not by the implementor: under an
      *> ALPHABET ... FOR NATIONAL ... ALSO phrase 12.3.7.4 GR7 k)6
      *> defines the order ("Literal-1 is the first character in the
      *> sequence of multiple characters defined at that ordinal
      *> position"), which is why the existing golden
      *> 2002/l1_char_national_also_positions says in its own header
      *> that it does NOT close item 22. Row 22 nevertheless documents
      *> the ALSO branch, and the code-location it names
      *> (NationalCollation.CharAt) is the ALSO reader, which cannot
      *> reach the undefined-order branch at all.
      *>
      *> THE BRANCH IS REACHABLE, THROUGH A DIFFERENT CLASS. An ALPHABET
      *> ... FOR NATIONAL IS LOCALE sequence is an algorithm, not a
      *> written order: characters the locale collates EQUALLY share an
      *> ordinal position and their relative order is undefined -
      *> exactly r2's second branch. WiseOwl COBOL's answer lives in
      *> LocaleCollation (determination L7: the positions are
      *> materialized once and CHAR takes "the lowest-coded member of a
      *> rank"), documented under the locale facility, never connected
      *> to item 22, and never measured on the NATIONAL arm -
      *> 2002/pb101_alphabet_locale_pcs is the ALPHANUMERIC arm and its
      *> CHAR leg round-trips "Q", which shares its rank with nobody, so
      *> it does not discriminate the tie rule either.
      *> TIE1 position 1 of a locale national sequence is the rank of
      *>      the COMPLETELY IGNORABLE characters, whose members the
      *>      locale does not order; L7 answers the lowest-coded of
      *>      them, U+0000, and FUNCTION ORD of its DISPLAY-OF image
      *>      under the NATIVE alphanumeric sequence is code unit + 1 =
      *>      1. An implementation returning the HIGHEST-coded member of
      *>      the rank, or the first member the collation table happens
      *>      to list, answers something else.
      *> TIE2 r2's third sentence - the same reference returns the same
      *>      character.
      *>
      *> WARNING - THE EXPECTED VALUES ARE DERIVED FROM DETERMINATION
      *> L7, WHICH IS THE IMPLEMENTOR'S OWN DOCUMENTATION BUT NOT ROW
      *> 22'S. If a run disagrees with them, the disagreement is itself
      *> the finding: the determination item 22 is required to document
      *> has no single written answer today.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1CNLOC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. GENERIC-BOX
           PROGRAM COLLATING SEQUENCE
               FOR NATIONAL IS LOC-NAT.
       SPECIAL-NAMES.
           ALPHABET LOC-NAT FOR NATIONAL IS LOCALE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 N-X   PIC N.
       01 A-X   PIC X.
       01 ORD-R PIC 9(6).
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION CHAR-NATIONAL(1) TO N-X
           MOVE FUNCTION DISPLAY-OF(N-X) TO A-X
           COMPUTE ORD-R = FUNCTION ORD(A-X)
           DISPLAY "TIE1=" ORD-R
           MOVE FUNCTION CHAR-NATIONAL(1) TO N-X
           MOVE FUNCTION DISPLAY-OF(N-X) TO A-X
           COMPUTE ORD-R = FUNCTION ORD(A-X)
           DISPLAY "TIE2=" ORD-R
           GOBACK.
       END PROGRAM L1CNLOC.
      *>--- test
      *> id: pb1543_nbsp_is_a_text_word_character
      *> rules: [DOC-A.1-23]
      *> accept: [2014, 2023]
      *> portable: unverified
      *>---
      *> EDITIONS. The rules below are the 2023 ones (2014 alike,
      *> §2014:7.2.1.4 3)). Before 2014 a text-word is a sequence of
      *> COBOL characters (§1985:III.2 (3), §2002:7.1.1.4 GR3), which
      *> U+00A0 is not, so at 85 and 2002 this operand is no text-word
      *> and the program is refused (kb/Work PB5608; witnesses
      *> pb5608-replace-text-word-non-cobol-character-refused-85 and
      *> pb5608-replace-partial-word-2-non-cobol-character-refused).
      *> kb/Work PB1543 - a character that only LOOKS like a space is
      *> an ordinary text-word character in COPY REPLACING / REPLACE:
      *> only the COBOL character space (and the tab and line end the
      *> lexer also treats as white space) separates text-words.
      *> RULES (each run through scripts/spec/cite.py --check):
      *>   8.3.5 1) "The COBOL character space is a separator" -> OK 1)
      *>   7.2.2.5 3) "any other character or sequence of contiguous
      *>     characters from the compile-time coded character set,
      *>     bounded by separators"                       -> OK 3)
      *>   DOC-A.1-23: no character is prohibited in a text-word.
      *> The REPLACE operand below is P, U+00A0 NO-BREAK SPACE, Q: ONE
      *> text-word.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   [12]  the two text-words P Q are not the one text-word
      *>         P<U+00A0>Q, so they are not replaced (splitting on
      *>         Unicode White_Space printed [OK]).
      *>   [OK]  P<U+00A0>Q is replaced by "OK".
       REPLACE ==P Q== BY =="OK"==.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1543NBSP85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P PIC X VALUE "1".
       01 Q PIC X VALUE "2".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "[" P Q "]"
           DISPLAY "[" P Q "]"
           GOBACK.
       END PROGRAM PB1543NBSP85.
      *>--- test
      *> id: gl2m2_ct_arith_mode
      *> rules: [DOC-A.1-29, GR-7.3.6.3-2, SR-7.3.6.2-2]
      *> accept: [2023]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.6.3 GR2 + §2023:7.3.6.2 SR2 (Annex A.1 item 29) — the
      *>   documented compile-time arithmetic mode and rounding
      *> Rules: §2023:7.3.6.3 GR2 "The implementor shall define and document
      *>   which mode of arithmetic is to be used when evaluating
      *>   compile-time arithmetic." -> OK  §2023:7.3.6.3 GR2
      *>   §2023:7.3.6.2 SR2 "The implementor shall define and document any
      *>   rules restricting the precision and/or magnitude and/or range
      *>   of permissible values for the intermediate results ... They
      *>   shall also document which intermediate rounding method is
      *>   used" -> OK  §2023:7.3.6.2 SR2
      *>   §2023:7.3.6.3 GR3 "The final result of the arithmetic expression
      *>   shall be truncated to the integer part of the value as
      *>   specified in 15.49, INTEGER-PART function" -> OK  §2023:7.3.6.3 GR3
      *>   §2023:13.10.4 GR4 "If arithmetic-expression-1 is specified, it is
      *>   evaluated in accordance with 7.3.6" -> OK  §2023:13.10.4 GR4
      *>   §2023:A.1 29) "Compile-Time Arithmetic (Mode of arithmetic used
      *>   and rules for intermediate data handling). This item is
      *>   required." -> OK  §2023:A.1 29)
      *> THE DOCUMENTED DETERMINATION (docs/CONFORMANCE.md row
      *>   DOC-A.1-29): one evaluator for constant entries and
      *>   directives; each intermediate result is a decimal number of
      *>   at most 28 digits after the point; an inexact intermediate
      *>   result is ROUNDED TO NEAREST, A TIE TO THE EVEN DIGIT
      *>   (division does not truncate); the final result is truncated
      *>   toward zero by GR3.
      *> DERIVATION of every .out line from that determination + GR3:
      *>   D1=002  2/3 -> 0.6666666666666666666666666667 (28 places,
      *>           rounded); *3 -> 2.0000000000000000000000000001;
      *>           GR3 -> 2. A truncating division gives 1.
      *>   D2=100  100/7 -> 14.285714285714285714285714286; *7 ->
      *>           100.00000000000000000000000000 (rounded to fit);
      *>           GR3 -> 100. A truncating division gives 99.
      *>   D3=000  1/3 -> 0.3333333333333333333333333333; *3 ->
      *>           0.9999999999999999999999999999; GR3 -> 0.
      *>   T1=002  5E-28/2 = 2.5E-28 is not representable in 28 places:
      *>           a TIE between 2E-28 and 3E-28 -> EVEN -> 2E-28;
      *>           *1E28 -> 2. Half-up rounding gives 3.
      *>   T2=008  15E-28/2 = 7.5E-28: a TIE -> EVEN -> 8E-28; *1E28
      *>           -> 8. Truncation or half-down gives 7.
      *>   IF-D1=2 / IF-D2=100  the same evaluator in a >>IF constant
      *>           conditional expression (7.3.8 via 7.3.6): 2/3*3 = 2
      *>           and 100/7*7 = 100 are TRUE.
      *>   Each constant is an integer (GR3), moved to PIC 999.
      *> 2023 dir ONLY: Annex E.2 6) "The mode of arithmetic used in
      *>   evaluating compile-time arithmetic expressions and the
      *>   handling of intermediate results is now explicitly
      *>   implementor defined." with "The previous COBOL Standard
      *>   required the use of an arithmetic mode that is no longer
      *>   supported." (both -> OK  §2023:E.2 6)). Below 2023 the mode was
      *>   prescribed, so this determination cannot set 2002/2014
      *>   output.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1G2M02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K-D1 CONSTANT AS 2 / 3 * 3.
       01 K-D2 CONSTANT AS 100 / 7 * 7.
       01 K-D3 CONSTANT AS 1 / 3 * 3.
       01 K-T1 CONSTANT AS
             0.0000000000000000000000000005 / 2
             * 10000000000000000000000000000.
       01 K-T2 CONSTANT AS
             0.0000000000000000000000000015 / 2
             * 10000000000000000000000000000.
       01 W-N PIC 999.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE K-D1 TO W-N
           DISPLAY "D1=" W-N
           MOVE K-D2 TO W-N
           DISPLAY "D2=" W-N
           MOVE K-D3 TO W-N
           DISPLAY "D3=" W-N
           MOVE K-T1 TO W-N
           DISPLAY "T1=" W-N
           MOVE K-T2 TO W-N
           DISPLAY "T2=" W-N
       >>IF 2 / 3 * 3 = 2
           DISPLAY "IF-D1=2"
       >>ELSE
           DISPLAY "IF-D1-NOT-2"
       >>END-IF
       >>IF 100 / 7 * 7 = 100
           DISPLAY "IF-D2=100"
       >>ELSE
           DISPLAY "IF-D2-NOT-100"
       >>END-IF
           GOBACK.
       END PROGRAM L1G2M02.
      *>--- test
      *> id: gl2m2-ct-arith-intermediate-overflow
      *> rules: [DOC-A.1-29, SR-7.3.6.2-2]
      *> portable: unverified
      *>---
      *> ISO §2023:7.3.6.2 SR2 (Annex A.1 item 29) — the DOCUMENTED magnitude
      *>   restriction on compile-time intermediate results
      *> Rule: "The implementor shall define and document any rules
      *>   restricting the precision and/or magnitude and/or range of
      *>   permissible values for the intermediate results needed to
      *>   evaluate the arithmetic expression."
      *>   cite.py --check 7.3.6.2 "The implementor shall define and
      *>     document any rules restricting the precision and/or
      *>     magnitude and/or range ..." -> OK  §2023:7.3.6.2 SR2
      *> The documented restriction (docs/CONFORMANCE.md DOC-A.1-29):
      *>   an intermediate result whose magnitude is not below about
      *>   7.9E28 is a compile-time error, COBOL1547 in a constant
      *>   entry - never a wrapped or truncated value; the row's own
      *>   example is 9999999999999999999999999999 * 10.
      *> The product below is 99999999999999999999999999990 (about
      *>   1.0E29), outside the documented range, so the constant entry
      *>   shall be refused. The entry is otherwise well formed (two
      *>   fixed-point literals, no exponentiation, no division by zero
      *>   - §2023:7.3.6.2 SR1 a) b) c)), so the only reason to reject is
      *>   the documented range.
      *> reject-at 2023 ONLY: Annex E.2 6) makes the mode implementor
      *>   defined from 2023 ("The previous COBOL Standard required the
      *>   use of an arithmetic mode that is no longer supported." ->
      *>   OK  §2023:E.2 6)); the earlier prescribed mode is not derivable
      *>   from specs/, so no 2002/2014 expectation is claimed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1G2M2N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K-OV CONSTANT AS 9999999999999999999999999999 * 10.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "COMPILED"
           STOP RUN.
