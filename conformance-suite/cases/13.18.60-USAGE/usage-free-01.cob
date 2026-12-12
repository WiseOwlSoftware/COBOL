*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb4235-pointer-operand-screen-word-below-2002
*> rules: [FMT-13.18.60.2]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 §2023:13.18.60.2 — USAGE POINTER is a COBOL-2002 usage. kb/Work PB4235 made a TO-less
      *> operand spelled with a §2023:8.10 screen word (AUTO, context-sensitive in the "screen description entry",
      *> a user-defined word elsewhere by §2023:8.3.2.1 SR3) the operand of a data description entry; this pins that
      *> the reading does not leak below the edition that introduced the usage — the introduction gate still
      *> names POINTER, and the entry is never refused as "'AUTO' is not a clause" (the PB4235 COBOL1941).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4235P8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AUTO IS TYPEDEF STRONG.
          05 A PIC X(2).
       01 DPT IS TYPEDEF USAGE POINTER AUTO.
       01 DP TYPE DPT.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
       END PROGRAM PB4235P8.
*>--- test
*> id: pb4235_pointer_operand_screen_word
*> rules: [FMT-13.18.60.2]
*> accept: [2002]
*> portable: unverified
*> main: yes
*>---
      *> ISO/IEC 1989:2023 §2023:13.18.60.2 with §2023:8.10 and §2023:8.3.2.1 SR3 — a TO-less pointer operand spelled with a
      *> SCREEN attribute word is the operand in a data description entry. kb/Work PB4235.
      *>
      *> §2023:13.18.60.2 prints `POINTER [ TO type-name-1 ]` and `PROGRAM-POINTER [ TO program-prototype-name-1 ]`
      *> with TO not underlined (folio 503, rendered), so by §2023:5.2.3 TO is an optional word that "may be written
      *> to add clarity". §2023:8.10 lists AUTO, BELL, SECURE (and ten more) as context-sensitive words whose
      *> construct is the "screen description entry", and §2023:8.3.2.1 SR3: "Context-sensitive words may be used as
      *> user-defined words and system-names in contexts other than the language construct in which they are
      *> defined". In WORKING-STORAGE the words below are therefore type-names and a program-prototype-name, and
      *> each TO-less entry declares EXACTLY the restriction its TO-full twin declares:
      *> §2023:13.18.60.4 GR23 — "If type-name-1 is specified, this data item is a restricted data-pointer."
      *> §2023:13.18.60.4 GR25 — "If program-prototype-name-1 is specified, this data item is a restricted
      *>   program-pointer."  §2023:13.18.60.3 SR18 — the TYPEDEF clause is specified for the subject.
      *> The observable proof is assignment between the twins: §2023:14.9.39.3 SR19 ("identifier-6 shall be the
      *> predefined address NULL or shall reference a data-pointer restricted to the same type") and SR22 (the
      *> program-pointer twin) ADMIT each copy only because both declarations name the same type / prototype.
      *> WHY EACH LEG CAN FAIL: a compiler that reads AUTO / SECURE / BELL as the screen clause keyword refuses the
      *> entry (the PB4235 defect: COBOL1941 "'AUTO' is not a clause of the data description entry"); one that
      *> drops the operand makes the first pointer unrestricted and the SET a compile-time error.
      *> COBOL-2002: POINTER, PROGRAM-POINTER, TYPEDEF and program prototypes are 2002 constructs.
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   AUTO-SAME    DA1 (POINTER AUTO) took W-A's address; DA2 (POINTER TO AUTO) copied it (SR19); pointers
      *>                that address the same item are equal (§2023:8.8.4.2.16).
      *>   SECURE-SAME  DS1 (POINTER SECURE) and DS2 (POINTER TO SECURE) likewise, over W-S.
      *>   BELL-SAME    PB1 (PROGRAM-POINTER BELL) took BELL's address; PB2 (… TO BELL) copied it (SR22).
      *>   CALLED 0042  CALL through PB2 activates BELL, which displays its argument.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BELL IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM BELL.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4235PO.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM BELL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AUTO IS TYPEDEF STRONG.
          05 A PIC X(2).
       01 SECURE IS TYPEDEF STRONG.
          05 S PIC 9(3).
       01 DAT1 IS TYPEDEF USAGE POINTER AUTO.
       01 DAT2 IS TYPEDEF USAGE POINTER TO AUTO.
       01 DST1 IS TYPEDEF USAGE POINTER SECURE.
       01 DST2 IS TYPEDEF USAGE POINTER TO SECURE.
       01 PBT1 IS TYPEDEF USAGE PROGRAM-POINTER BELL.
       01 PBT2 IS TYPEDEF USAGE PROGRAM-POINTER TO BELL.
       01 DA1 TYPE DAT1.
       01 DA2 TYPE DAT2.
       01 DS1 TYPE DST1.
       01 DS2 TYPE DST2.
       01 PB1 TYPE PBT1.
       01 PB2 TYPE PBT2.
       01 W-A TYPE AUTO.
       01 W-S TYPE SECURE.
       01 WS-N PIC 9(4) VALUE 0042.
       PROCEDURE DIVISION.
       MAIN.
           SET DA1 TO ADDRESS OF W-A
           SET DA2 TO DA1
           IF DA2 = DA1
               DISPLAY "AUTO-SAME"
           ELSE
               DISPLAY "AUTO-DIFF"
           END-IF
           SET DS1 TO ADDRESS OF W-S
           SET DS2 TO DS1
           IF DS2 = DS1
               DISPLAY "SECURE-SAME"
           ELSE
               DISPLAY "SECURE-DIFF"
           END-IF
           SET PB1 TO ADDRESS OF PROGRAM BELL
           SET PB2 TO PB1
           IF PB2 = PB1
               DISPLAY "BELL-SAME"
           ELSE
               DISPLAY "BELL-DIFF"
           END-IF
           CALL PB2 USING WS-N
           STOP RUN.
       END PROGRAM PB4235PO.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BELL.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           DISPLAY "CALLED " L-X
           GOBACK.
       END PROGRAM BELL.
*>--- test
*> id: pb848_pointer_usage_to_optional
*> rules: [FMT-13.18.60.2]
*> accept: [2014]
*> portable: unverified
*> main: yes
*>---
      *> ISO/IEC 1989:2023 §2023:13.18.60.2 — TO is an OPTIONAL word in all three pointer usages. kb/Work PB848.
      *>
      *> The printed general format (folio 503, RENDERED) reads `POINTER [ TO type-name-1 ]`,
      *> `FUNCTION-POINTER TO function-prototype-name-1` and `PROGRAM-POINTER [ TO program-prototype-name-1 ]`
      *> with the underline rule under POINTER / FUNCTION-POINTER / PROGRAM-POINTER only. §2023:5.2.3 — an optional
      *> word "may be written to add clarity" and its omission changes nothing, so each TO-less entry below
      *> declares EXACTLY the restriction its TO-full twin declares:
      *> §2023:13.18.60.4 GR23 — "If type-name-1 is specified, this data item is a restricted data-pointer."
      *> §2023:13.18.60.4 GR25 — "If program-prototype-name-1 is specified, this data item is a restricted
      *>   program-pointer."  §2023:13.18.60.3 SR18/SR19 — the TYPEDEF clause is specified for those subjects.
      *> §2023:13.18.60.4 GR26 — a function-pointer is restricted to the prototype its operand names.
      *> The observable proof of "the same restriction" is assignment between the twins: §2023:14.9.39.3 SR19
      *> (data-pointers restricted to the same type), SR22 (program-pointers whose prototypes have the same
      *> signature) and SR20 (function-pointers likewise) each ADMIT the copy only because the TO-less and
      *> TO-full declarations name the same type / prototype; a TO-less operand that parsed as nothing would
      *> make the receiver unrestricted-vs-restricted and the copy a compile-time error.
      *> This is a 2014 program because FUNCTION-POINTER is a COBOL-2014 usage; POINTER and PROGRAM-POINTER are
      *> 2002 (the negative pb848-function-pointer-to-less-below-2014 pins that the relaxation does not leak).
      *>
      *> EXPECTED OUTPUT, derived line by line:
      *>   DP-SAME      DP1 (POINTER REC-T) took W's address; DP2 (POINTER TO REC-T) copied it (SR19), so the
      *>                two are equal (§2023:8.8.4.2.16 — pointers are equal when they address the same item).
      *>   FP-SAME      FP1 (FUNCTION-POINTER PBF848) holds PBF848's address; FP2 (… TO PBF848) copied it.
      *>   FP-CALL 42   FUNCTION PBF848(21) doubles its argument (the prototype both pointers are restricted to).
      *>   PP-SAME      PP1 (PROGRAM-POINTER PBT848) took the program's address; PP2 (… TO PBT848) copied it.
      *>   CALLED 0042  CALL through PP2 activates PBT848, which displays its argument.
      *> kb/Work PB989 - ISO 12.3.8.4 GR10 a): the details come from a program definition specified PREVIOUSLY in the
      *> compilation group; a definition that follows the REPOSITORY entry is not one. The callee below is therefore
      *> given a program prototype definition (11.10.2 Format 2) ahead of every other unit (10.6.2 SR1), which
      *> supplies the details under GR10 b) - the same signature as the definition (10.6.2 SR2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT848 IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
       END PROGRAM PBT848.
       IDENTIFICATION DIVISION.
       FUNCTION-ID. PBF848.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-ARG PIC S9(4).
       01 L-RES PIC S9(9).
       PROCEDURE DIVISION USING L-ARG RETURNING L-RES.
           COMPUTE L-RES = L-ARG * 2
           GOBACK.
       END FUNCTION PBF848.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB848PU.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           FUNCTION PBF848
           PROGRAM PBT848.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 REC-T IS TYPEDEF STRONG.
          05 A PIC X(2).
       01 DPT1 IS TYPEDEF USAGE POINTER REC-T.
       01 DPT2 IS TYPEDEF USAGE POINTER TO REC-T.
       01 PPT1 IS TYPEDEF USAGE PROGRAM-POINTER PBT848.
       01 PPT2 IS TYPEDEF USAGE PROGRAM-POINTER TO PBT848.
       01 DP1 TYPE DPT1.
       01 DP2 TYPE DPT2.
       01 FP1 USAGE FUNCTION-POINTER PBF848.
       01 FP2 USAGE FUNCTION-POINTER TO PBF848.
       01 PP1 TYPE PPT1.
       01 PP2 TYPE PPT2.
       01 W TYPE REC-T.
       01 WS-N PIC 9(4) VALUE 0042.
       01 WS-R PIC 9(9).
       PROCEDURE DIVISION.
       MAIN.
           SET DP1 TO ADDRESS OF W
           SET DP2 TO DP1
           IF DP2 = DP1
               DISPLAY "DP-SAME"
           ELSE
               DISPLAY "DP-DIFF"
           END-IF
           SET FP1 TO ADDRESS OF FUNCTION PBF848
           SET FP2 TO FP1
           IF FP2 = FP1
               DISPLAY "FP-SAME"
           ELSE
               DISPLAY "FP-DIFF"
           END-IF
           COMPUTE WS-R = FUNCTION PBF848(21)
           DISPLAY "FP-CALL " WS-R
           SET PP1 TO ADDRESS OF PROGRAM PBT848
           SET PP2 TO PP1
           IF PP2 = PP1
               DISPLAY "PP-SAME"
           ELSE
               DISPLAY "PP-DIFF"
           END-IF
           CALL PP2 USING WS-N
           STOP RUN.
       END PROGRAM PB848PU.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PBT848.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L-X PIC 9(4).
       PROCEDURE DIVISION USING L-X.
           DISPLAY "CALLED " L-X
           GOBACK.
       END PROGRAM PBT848.
*>--- test
*> id: pb95_bare_usage_keywords
*> rules: [FMT-13.18.60.2]
*> accept: [2023]
*> portable: unverified
*>---
      *> PB95 - ISO 13.18.60.2 makes [USAGE IS] optional for EVERY usage: POINTER, OBJECT REFERENCE, NATIONAL, BIT,
      *> PROGRAM-POINTER (and FUNCTION-POINTER) were rejected without the USAGE keyword while DISPLAY / COMP /
      *> BINARY / INDEX / the FLOAT-* forms parsed bare. Every bare usage now parses; the 2002 words that are user
      *> words at 85 (NATIONAL, BIT, PROGRAM-POINTER, FUNCTION-POINTER) sit behind the edition predicate so an '85
      *> item NAMED BIT still parses. Found landing PB79.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB95BU.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 P POINTER.
       01 O OBJECT REFERENCE.
       01 PP PROGRAM-POINTER.
       01 N PIC N(2) NATIONAL VALUE N"ab".
       01 B PIC 1(3) BIT VALUE B"101".
       01 X PIC X(2) DISPLAY VALUE "hi".
       PROCEDURE DIVISION.
           DISPLAY N B X " B-BYTES=" FUNCTION BYTE-LENGTH(B).
           IF P = NULL AND O = NULL AND PP = NULL DISPLAY "NULLS" END-IF.
           GOBACK.
END PROGRAM PB95BU.
*>--- test
*> id: pb495-inherited-usage-forbids-picture
*> rules: [GR-13.18.60.4-1]
*> portable: unverified
*>---
*> kb/Work PB495 — ISO 13.16.3 SR8: "The PICTURE clause shall not be specified for the subject of a RENAMES
*> clause or for an item whose usage is binary-char, binary-short, binary-long, binary-double, float-short,
*> float-long, float-extended, index, message-tag, object reference, pointer, function-pointer, or
*> program-pointer." A's usage IS binary-long: 13.18.60.4 GR1 says a group-level USAGE clause "applies only
*> to each elementary item in the group", so the clause written on G is A's clause, and SR8 forbids A's
*> PICTURE exactly as it forbids `05 A PIC 9(2) USAGE BINARY-LONG.` -- the same verdict, the same
*> COBOL0870, for the same item written two ways. Before PB495 the inherited spelling was accepted in
*> SILENCE and A bound as a 2-byte USAGE DISPLAY item, where BINARY-LONG is 4 bytes.
*> BINARY-LONG is a COBOL-2002 addition, so 85 rejects it through the introduction gate (COBOL0900)
*> rather than through this rule and is not claimed here.
IDENTIFICATION DIVISION.
PROGRAM-ID. NEGPB495B.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 G USAGE BINARY-LONG.
   05 A PIC 9(2).
PROCEDURE DIVISION.
    DISPLAY "X".
    STOP RUN.
*>--- test
*> id: pb570-group-no-sign-below-2023
*> rules: [GR-13.18.60.4-11]
*> portable: unverified
*>---
      *> ISO Annex E.3.2 item 5 - "The NO SIGN phrase of the USAGE clause. The USAGE clause has been enhanced to
      *> allow the representation of a PACKED-DECIMAL data item in the storage of the computer to contain no sign
      *> value." A COBOL-2023 introduction, so the phrase is not COBOL-85 / 2002 / 2014 source in EITHER of its
      *> two legal spellings. The elementary spelling has been gated since the phrase landed; this fixture pins
      *> the GROUP spelling, whose SR31 screen and whose GR11 width were both lost before kb/Work PB570 - an
      *> edition gate that fires on only one of a construct's spellings is the edition-gate sweep's own failure
      *> mode (feedback_edition_gate_sweep).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB570NEGEDITION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  GS USAGE PACKED-DECIMAL WITH NO SIGN.
           05  W1  PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY W1
           STOP RUN.
*>--- test
*> id: usage_packed_no_sign
*> rules: [GR-13.18.60.4-11]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO/IEC 1989:2023 USAGE clause §2023:13.18.60.4 GR11 — PACKED-DECIMAL WITH NO SIGN reserves no sign nibble (SR31 forbids
      *> 'S'); the value is always considered zero-or-positive. The ONLY observable difference from plain unsigned
      *> packed is the byte width: NO SIGN = ceil(Digits/2); plain packed = Digits/2+1 (still a sign nibble). The
      *> delta shows only for EVEN digit counts — 9(6): 3 vs 4. A negative MOVE stores the magnitude (§2023:8.5.1.2).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOSIGN23.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-PLAIN   PIC 9(6) PACKED-DECIMAL.
       01 WS-NOSIGN  PIC 9(6) PACKED-DECIMAL WITH NO SIGN.
       PROCEDURE DIVISION.
       MAIN.
           MOVE -150 TO WS-NOSIGN
           DISPLAY "VAL=" WS-NOSIGN
           DISPLAY "BL-PLAIN=" FUNCTION BYTE-LENGTH(WS-PLAIN)
           DISPLAY "BL-NOSIGN=" FUNCTION BYTE-LENGTH(WS-NOSIGN)
           GOBACK.
END PROGRAM NOSIGN23.
*>--- test
*> id: binary_usage
*> rules: [GR-13.18.60.4-12]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:13.18.60 — COBOL-2002 fixed-width binary usages BINARY-CHAR/SHORT/LONG/DOUBLE.
      *> No PICTURE; native two's-complement of 1/2/4/8 bytes. SIGNED is the default; UNSIGNED
      *> widens the positive range. Realized as COMP-5 (full binary capacity) at runtime.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. BINUSAGE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BC   USAGE BINARY-CHAR.
       01 BCU  USAGE BINARY-CHAR UNSIGNED.
       01 BS   USAGE BINARY-SHORT.
       01 BL   USAGE BINARY-LONG.
       01 BD   USAGE BINARY-DOUBLE.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 127 TO BC.
           DISPLAY "BC=" BC.
           MOVE -128 TO BC.
           DISPLAY "BCNEG=" BC.
           MOVE 255 TO BCU.
           DISPLAY "BCU=" BCU.
           MOVE 30000 TO BS.
           ADD 2000 TO BS.
           DISPLAY "BS=" BS.
           MOVE 2000000000 TO BL.
           DISPLAY "BL=" BL.
           MOVE 9000000000000000000 TO BD.
           DISPLAY "BD=" BD.
           MOVE 100 TO BC.
           COMPUTE BL = BC * 10.
           DISPLAY "COMP=" BL.
           GOBACK.
END PROGRAM BINUSAGE.
*>--- test
*> id: pb495_group_usage_standard_float
*> rules: [GR-13.18.60.4-12, GR-13.18.60.4-13, GR-13.18.60.4-14, GR-13.18.60.4-15, GR-13.18.60.4-21]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB495 — the COBOL-2014 leg of ISO §2023:13.18.60.4 GR1 ("If the USAGE clause is specified or implied
      *> at a group level, it applies only to each elementary item in the group"), over the phrases 2014 added
      *> and over the SIGNED/UNSIGNED phrase GR21's second sentence governs.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   FLOAT-BINARY-32 = 4 bytes and FLOAT-BINARY-64 = 8. §2023:13.18.60.4 GR14/GR15 PIN each to a named
      *>     ISO/IEC 60559:2020 basic binary interchange format — binary32 and binary64 — whose widths are 4 and
      *>     8 bytes by that standard, not by an implementor choice. The values pin the FORMAT, not just the
      *>     width: 16777217 = 2**24+1 is not representable in binary32 and rounds to 16777216, while binary64
      *>     holds it exactly, which is the sharpest single discriminator between the two.
      *>   BINARY-SHORT SIGNED and UNSIGNED are both 2 bytes — §2023:13.18.60.4 GR21 sentence 2: "The length and
      *>     alignment of a data item described with the SIGNED phrase shall be the same as the length and
      *>     alignment of a data item described with the UNSIGNED phrase." The UNSIGNED phrase written on the
      *>     GROUP entry reaches the leaf with the usage, so US holds 65535 (GR12's unsigned range) where the
      *>     signed twin could not.
      *> Before PB495 every leaf below was a ZERO-LENGTH cell with no diagnostic: the group clause "specified
      *> nothing", where GR14/GR15 say the phrase specifies that the data item IS in that interchange format.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB495GR1F.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G-B32 USAGE FLOAT-BINARY-32.
           05 A-B32.
       01 G-B64 USAGE FLOAT-BINARY-64.
           05 A-B64.
       01 G-SGN USAGE BINARY-SHORT SIGNED.
           05 A-SGN.
       01 G-UNS USAGE BINARY-SHORT UNSIGNED.
           05 A-UNS.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 16777217 TO A-B32
           MOVE 16777217 TO A-B64
           MOVE -32768 TO A-SGN
           MOVE 65535 TO A-UNS
           DISPLAY "W=" FUNCTION BYTE-LENGTH(A-B32)
               " " FUNCTION BYTE-LENGTH(A-B64)
               " " FUNCTION BYTE-LENGTH(A-SGN)
               " " FUNCTION BYTE-LENGTH(A-UNS)
           DISPLAY "F=" A-B32 " " A-B64
           DISPLAY "N=" A-SGN " " A-UNS
           GOBACK.
END PROGRAM PB495GR1F.
*>--- test
*> id: float_usage
*> rules: [GR-13.18.60.4-13]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO 13.18 — standard floating-point USAGE FLOAT-SHORT (IEEE-754 single = COMP-1), FLOAT-LONG
      *> (IEEE-754 double = COMP-2), and FLOAT-EXTENDED (mapped to double — .NET has no native quad).
      *> 10.5*2 = 21, 100.25*4 = 401, 250.5*2 = 501.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-S USAGE FLOAT-SHORT.
       01 WS-L FLOAT-LONG.
       01 WS-X USAGE FLOAT-EXTENDED.
       01 WS-R PIC 9(4).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 10.5 TO WS-S.
           COMPUTE WS-R = WS-S * 2.
           DISPLAY "S=" WS-R.
           MOVE 100.25 TO WS-L.
           COMPUTE WS-R = WS-L * 4.
           DISPLAY "L=" WS-R.
           MOVE 250.5 TO WS-X.
           COMPUTE WS-R = WS-X * 2.
           DISPLAY "X=" WS-R.
           GOBACK.
END PROGRAM FLTEST.
*>--- test
*> id: float_binary
*> rules: [GR-13.18.60.4-14, GR-13.18.60.4-15]
*> accept: [2014]
*> portable: unverified
*>---
      *> FLOAT-BINARY-32 / FLOAT-BINARY-64 (ISO 13.18.60.4 GR14 / GR15,
      *> COBOL-2014): the IEEE-754 binary32 / binary64 interchange formats,
      *> mapped EXACTLY to native float / double (the pinned ISO/IEC 60559
      *> formats are conforming). Arithmetic into a fixed receiver (integer
      *> results avoid float-display precision). Typed-native; no byte substrate.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FLOAT-BINARY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-B32 USAGE FLOAT-BINARY-32.
       01 WS-B64 USAGE FLOAT-BINARY-64.
       01 WS-R   PIC 9(5).
       PROCEDURE DIVISION.
       MAIN.
           MOVE 10.5 TO WS-B32.
           COMPUTE WS-R = WS-B32 * 2.
           DISPLAY "B32MUL=" WS-R.
           MOVE 100.25 TO WS-B64.
           COMPUTE WS-R = WS-B64 * 4.
           DISPLAY "B64MUL=" WS-R.
           COMPUTE WS-B64 = WS-B32 + WS-B64.
           COMPUTE WS-R = WS-B64.
           DISPLAY "SUM=" WS-R.
      *> FUNCTION BYTE-LENGTH folds to the pinned IEEE byte widths
      *> (13.18.60.4 GR14/GR15): binary32 = 4 bytes, binary64 = 8 bytes.
           MOVE FUNCTION BYTE-LENGTH(WS-B32) TO WS-R.
           DISPLAY "B32BYTES=" WS-R.
           MOVE FUNCTION BYTE-LENGTH(WS-B64) TO WS-R.
           DISPLAY "B64BYTES=" WS-R.
           GOBACK.
END PROGRAM FLOAT-BINARY.
*>--- test
*> id: pb572_national_redefines_receiver
*> rules: [GR-13.18.60.4-2]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB572 - A NATIONAL LEAF REACHED THROUGH A REDEFINES VIEW IS A MOVE RECEIVER LIKE ANY OTHER.
      *>
      *> 13.18.60.4 GR2: "The USAGE clause specifies the manner in which a data item is represented in the
      *> storage of a computer. It does not affect the use of the data item". A PIC X(6) DISPLAY leaf under
      *> a redefined record is a MOVE receiver, so the PIC N(3) NATIONAL leaf in the same position is one
      *> too; 14.9.25.4 GR6 a) admits a national receiving operand with "alignment and any necessary space
      *> filling ... as defined in 14.6.8". The program was once refused with COBOL0899 ("a reference
      *> shape WiseOwl COBOL does not yet implement as a receiver") on the redefined side of the class; the
      *> REDEFINES-over-national refusal was removed by PB231, and this golden pins all three positions.
      *>
      *> EXPECTED VALUES, DERIVED:
      *>   R1 - A (redefined record's national leaf) receives N"ABC" whole: ABC.
      *>   R2 - A2 (a national leaf in the REDEFINING record) receives N"XYZ" whole: XYZ.
      *>   R3 - K2 (an elementary PIC N(2) REDEFINES K1 PIC X(4)) receives N"PQ": PQ.
      *>   R4 - MOVE A TO K2: national to national, 14.6.8.5 "aligned at the leftmost character position
      *>        in the data item with space fill or truncation to the right" - K2 holds 2 positions: AB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB572NRV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 A PIC N(3) USAGE NATIONAL.
       01 H REDEFINES G.
          05 B PIC X(6).
       01 G2.
          05 B2 PIC X(6).
       01 H2 REDEFINES G2.
          05 A2 PIC N(3) USAGE NATIONAL.
       01 K.
          05 K1 PIC X(4).
          05 K2 REDEFINES K1 PIC N(2) USAGE NATIONAL.
       PROCEDURE DIVISION.
       MAIN.
           MOVE N"ABC" TO A
           DISPLAY "R1=[" A "]"
           MOVE N"XYZ" TO A2
           DISPLAY "R2=[" A2 "]"
           MOVE N"PQ" TO K2
           DISPLAY "R3=[" K2 "]"
           MOVE A TO K2
           DISPLAY "R4=[" K2 "]"
           GOBACK.
END PROGRAM PB572NRV.
