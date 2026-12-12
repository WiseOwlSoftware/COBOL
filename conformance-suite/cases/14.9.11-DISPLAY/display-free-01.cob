*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: l1_display_format1_elements
*> rules: [FMT-14.9.11.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.2 — the DISPLAY statement's GENERAL FORMATS. Format 1 (device) prints:
      *>     DISPLAY { identifier-1 | literal-1 } … [ UPON mnemonic-name-1 ] [ WITH NO ADVANCING ]
      *>              [ END-DISPLAY ]
      *> with DISPLAY, NO, ADVANCING and END-DISPLAY underlined and WITH and UPON's bracket optional.
      *>
      *> DERIVED BEFORE MEASURING, element for element:
      *>   · the brace repeats with "…", so ONE statement takes a LIST of operands mixing identifier-1 and
      *>     literal-1 freely, and §2023:14.9.11.4 GR1 transfers "the content of each operand … in the order
      *>     listed" — one concatenated line, no separators of the compiler's own.
      *>   · an identifier includes a FUNCTION-IDENTIFIER (§2023:8.4.4.1), so FUNCTION UPPER-CASE(x) is a legal
      *>     identifier-1.
      *>   · a figurative constant is a literal-1, and §2023:14.9.11.4 GR3 says "only a single occurrence of
      *>     the figurative constant is displayed" — SPACE contributes exactly one space, not the width of
      *>     any neighbouring item.
      *>   · WITH is NOT underlined, so `NO ADVANCING` without it is the same statement (§2023:5.2.3).
      *>   · END-DISPLAY is optional, so the same list is legal with and without it.
      *> The UPON phrase's own element is pinned by conformance:cases/14.9.11-DISPLAY/l1_display_standard_device, which
      *> discriminates SYSERR from the standard display device; it is not repeated here.
      *>
      *> FORMAT 2 (screen) IS NOT EXERCISED, AND ITS ABSENCE IS DOCUMENTED, NOT MISSING. Annex A.4.2
      *> (ACCEPT and DISPLAY screen handling) is recorded "Not claimed" in docs/CONFORMANCE.md, and Annex
      *> A.4.1 admits an optional element's syntax "only when support for that language element is claimed
      *> by the implementor" — so screen-name-1, the AT LINE/COLUMN phrase and the [NOT] ON EXCEPTION pair
      *> are refused BY NAME (COBOL1707), witnessed by conformance:wiseowl/cases/14.9.11-DISPLAY/a42-display-screen-minimal
      *> and conformance:wiseowl/cases/14.9.11-DISPLAY/a42-display-screen-positioned.
      *>
      *> DERIVED OUTPUT:
      *>   A=0042|abc   four operands: literal, PIC 9(4) item (stored digits), literal, PIC X(3) item.
      *>   S=[ ]        the figurative constant contributes ONE space between the two literals.
      *>   F=ABC        the function-identifier operand.
      *>   N1N2!        two NO ADVANCING statements (one with WITH, one without) and a terminating one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPF1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-A PIC 9(4) VALUE 42.
       01 WS-B PIC X(3) VALUE "abc".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "A=" WS-A "|" WS-B END-DISPLAY
           DISPLAY "S=[" SPACE "]"
           DISPLAY "F=" FUNCTION UPPER-CASE(WS-B)
           DISPLAY "N1" WITH NO ADVANCING
           DISPLAY "N2" NO ADVANCING
           DISPLAY "!" END-DISPLAY
           GOBACK.
END PROGRAM L1DSPF1.
*>--- test
*> id: pb2499-display-mnemonic-subscript
*> rules: [FMT-14.9.11.2]
*> portable: unverified
*>---
      *> ISO 1989:2023 §2023:14.9.11.2 Format 1: DISPLAY ... [ UPON mnemonic-name-1 ]. A mnemonic-name "identifies an implementor-defined
      *> device-name, feature-name, or switch-name" (§2023:8.3.2.2.16): a word with no data description, so it
      *> takes no subscript or reference modification, and no qualified format of §2023:8.4.2.2.2 names one.
      *> MYOUT written with a subscript is no DISPLAY statement at any edition. COBOL2269 (kb/Work PB2499).
      *> DISPLAY's slot was already a word; the parse error now names the rule.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB2499DS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSOUT IS MYOUT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-G.
          05 WS-X PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MP.
           DISPLAY WS-X UPON MYOUT (1).
           STOP RUN.
*>--- test
*> id: l1_display_standard_device
*> rules: [FMT-14.9.11.2, DOC-A.1-59]
*> accept: [2023]
*> portable: unverified
*>---
      *> ISO §2023:14.9.11.4 GR8 DISPLAY statement — the implementor's STANDARD DISPLAY DEVICE (Annex A.1 item 59,
      *> docs/CONFORMANCE.md#DOC-A.1-59).
      *>   python scripts/spec/cite.py --check 14.9.11.4 "If the UPON phrase is not specified, the implementor's
      *>   standard display device is used."  ->  OK  §2023:14.9.11.4 GR8
      *> and the device NAMES the UPON phrase may reach are the implementor's too:
      *>   python scripts/spec/cite.py --check 12.3.7.3 "The implementor shall specify the names that are
      *>   available for switch-name-1, feature-name-1, and device-name-1."  ->  OK  §2023:12.3.7.3 SR8
      *>   python scripts/spec/cite.py --check 14.9.11.3 "shall be associated with an implementor-defined
      *>   device-name that is identified in the operating environment as a hardware or software device capable
      *>   of receiving data from the program"  ->  OK  §2023:14.9.11.3 SR2
      *>
      *> THE DETERMINATION UNDER TEST (row 59): with UPON omitted the standard display device is the process
      *> STANDARD OUTPUT stream; the output-capable device-names are CONSOLE and SYSOUT (both -> standard output)
      *> and SYSERR (-> standard error). The corpus harness compares STANDARD OUTPUT only, so the three arms are
      *> distinguishable from a COBOL program: two lines appear, one does not.
      *>
      *>   NOUPON=STDOUT   GR8 — no UPON phrase, so the standard display device is used, and this line appears
      *>                   on standard output.
      *>   CONSOLE=STDOUT  the CONSOLE device-name resolves to the SAME stream as the GR8 default.
      *>   SYSOUT=STDOUT   so does SYSOUT — the two spellings are one device, not two.
      *>   (no SYSERR line) ⛔ THE DISCRIMINATOR. `DISPLAY … UPON L1-ERR` is executed and its text is ABSENT
      *>                   from this file: SYSERR is a DIFFERENT device from the standard display device, and an
      *>                   implementation that routed every device-name to standard output would print
      *>                   "SYSERR=NOTSTDOUT" between the SYSOUT and TAIL lines and fail here.
      *>   TAIL=SEEN       the run continued past the SYSERR display — it is a device, not a diagnostic.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPDEV.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CONSOLE IS L1-CONS
           SYSOUT IS L1-OUT
           SYSERR IS L1-ERR.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "NOUPON=STDOUT"
           DISPLAY "CONSOLE=STDOUT" UPON L1-CONS
           DISPLAY "SYSOUT=STDOUT" UPON L1-OUT
           DISPLAY "SYSERR=NOTSTDOUT" UPON L1-ERR
           DISPLAY "TAIL=SEEN"
           GOBACK.
END PROGRAM L1DSPDEV.
*>--- test
*> id: comp5_display_beyond_picture
*> rules: [GR-14.9.11.4-1, DOC-A.1-56, GR-14.9.11.4-10]
*> accept: [2002, 2023]
*> portable: unverified
*>---
      *> kb/Work R13 - OWNER DECISION 2026-08-08: follow GnuCOBOL on DISPLAY of a BinaryCapacity item
      *> holding a beyond-PICTURE value (the vendors are split; 14.9.11.4 GR1 makes the conversion
      *> implementor-defined - CONFORMANCE.md section 7 item 56). R13 took GnuCOBOL's rendering to be
      *> the PICTURE-DIGIT IMAGE (the value mod 10^digits, 446744073709551615 here); kb/Work PB3505
      *> (owner decision PB3467, 2026-10-21) measured GnuCOBOL 3.2.0 on 2026-10-22 and it prints the
      *> WHOLE value, the container's twenty digits: so the default `--numeric-display decimal` shows
      *> 18446744073709551615, and the cut is the `digits` form's (wiseowl/cases/14.9.11-DISPLAY/
      *> pb3505_display_comp5_beyond_picture_digits). The value is also reachable through the
      *> spec-fixed MOVE path (14.9.25.4 GR6a: PIC 9(20) holds all twenty digits), the second line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R13PIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9(18) COMP-5.
       01 BIG PIC 9(20).
       PROCEDURE DIVISION.
           MOVE 18446744073709551615 TO W
           DISPLAY W
           MOVE W TO BIG
           DISPLAY BIG.
           GOBACK.
END PROGRAM R13PIN.
*>--- test
*> id: pb148_display_forms
*> rules: [GR-14.9.11.4-1, GR-14.9.11.4-6, DOC-A.1-56]
*> accept: [2002]
*> portable: unverified
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB148DF.
      *> kb/Work PB148 - ISO 14.9.11.4 GR3 sentence 1: ALL literal-1
      *> displays a SINGLE occurrence of the literal (alphanumeric, hex
      *> and boolean spellings); GR1 + A.1 item 56: a signed non-DISPLAY
      *> usage renders a leading '-' when negative and NO sign character
      *> otherwise (a variable-width sending item - the determination in
      *> CONFORMANCE.md item 56); a PICTURE-less float renders the
      *> shortest-round-trip image; a boolean item its '0'/'1' characters.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 SC PIC S9(4) COMP VALUE -123.
       01 SP2 PIC S9(4) COMP VALUE 123.
       01 FL USAGE COMP-2 VALUE 1.5.
       01 BL PIC 1(3) VALUE B"101".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "[" ALL "AB" "]"
           DISPLAY "[" ALL X"43" "]"
           DISPLAY "[" ALL B"101" "]"
           DISPLAY "[" SC "]" SP2 "]"
           DISPLAY "[" FL "]"
           DISPLAY "[" BL "]"
           GOBACK.
END PROGRAM PB148DF.
*>--- test
*> id: pb244_pointer_group_transfer
*> rules: [GR-14.9.11.4-4, GR-14.9.11.4-6, DOC-A.1-217]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work PB244 shape (a) - a strongly-typed group with a class pointer leaf is a legal DISPLAY operand
      *> (ISO 1989:2023 14.9.11.3 SR1 bars only an identifier referencing a data item of class message-tag, object
      *> or pointer; a strongly-typed group's class is its type-name, 8.5.2.1) and a legal MOVE sender (14.9.25.3
      *> SR2 constrains only a strongly-typed RECEIVER). 14.9.11.4 GR1 leaves the device conversion to the
      *> implementor: CONFORMANCE.md A.1 item 56 - the group's storage image, each pointer leaf as its 8 storage
      *> positions holding the pointer's storage image (A.1 item 216, kb/Work PB1071: NULL is the zero address; it
      *> was 8 reserved spaces before), never the managed reference. Width = 3 + 8 + 2 x (2 + 8) + 2 = 33.
      *> The image bytes of a non-NULL pointer are the implementor's (13.18.60.4 GR23) and are control characters,
      *> so this program moves the group to alphanumeric receivers (the same one-way image DISPLAY writes) and
      *> shows the characters around the pointer leaves, asking of each leaf's 8 positions only what the
      *> determination fixes: NULL = LOW-VALUES, a set pointer is not.
      *>   R1 = {abc|12|34|zz|       }   MOVE to PIC X(40): 33 characters + 7 spaces (GR4)
      *>   R2 = <abc|12|34|zz|       >    MOVE to a 45-position alphanumeric group: 33 characters + 12 spaces
      *>   R3 = 33                        FUNCTION LENGTH agrees with the image width
      *> Before the fix these MOVEs compiled and aborted at run time with the Tier-C "pointer/object-class leaf" loud.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB244PTRGRP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GPT IS TYPEDEF STRONG.
          05 GA PIC X(3).
          05 GP USAGE POINTER.
          05 GS OCCURS 2.
             10 GSN PIC 9(2).
             10 GSP USAGE PROGRAM-POINTER.
          05 GZ PIC X(2).
       01 WS-GP TYPE GPT.
       01 WS-X PIC X(4) VALUE "wxyz".
       01 WS-PX USAGE POINTER.
       01 WS-DST PIC X(40).
       01 WS-D2 PIC X(45).
       PROCEDURE DIVISION.
       MAIN.
           MOVE "abc" TO GA OF WS-GP
           MOVE 12 TO GSN OF WS-GP (1)
           MOVE 34 TO GSN OF WS-GP (2)
           MOVE "zz" TO GZ OF WS-GP
           SET WS-PX TO ADDRESS OF WS-X
           SET GP OF WS-GP TO WS-PX
           MOVE WS-GP TO WS-DST
           DISPLAY "{" WS-DST(1:3) "|" WS-DST(12:2) "|" WS-DST(22:2)
               "|" WS-DST(32:2) "|" WS-DST(34:7) "}"
           IF WS-DST(4:8) = LOW-VALUES
              DISPLAY "GP=NULL-IMAGE"
           ELSE
              DISPLAY "GP=ADDRESS-IMAGE"
           END-IF
           IF WS-DST(14:8) = LOW-VALUES AND WS-DST(24:8) = LOW-VALUES
              DISPLAY "GSP=NULL-IMAGE"
           ELSE
              DISPLAY "GSP=ADDRESS-IMAGE"
           END-IF
           MOVE WS-GP TO WS-D2
           DISPLAY "<" WS-D2(1:3) "|" WS-D2(12:2) "|" WS-D2(22:2) "|"
               WS-D2(32:2) "|" WS-D2(34:12) ">"
           SET GP OF WS-GP TO NULL
           MOVE WS-GP TO WS-DST
           IF WS-DST(4:8) = LOW-VALUES
              DISPLAY "GP-AFTER-NULL=NULL-IMAGE"
           ELSE
              DISPLAY "GP-AFTER-NULL=ADDRESS-IMAGE"
           END-IF
           DISPLAY FUNCTION LENGTH (WS-GP)
           GOBACK.
END PROGRAM PB244PTRGRP.
*>--- test
*> id: initialize_phrases
*> rules: [GR-14.9.11.4-4, GR-14.9.11.4-6, SR-14.9.20.3-8, GR-14.9.20.4-5, GR-14.9.20.4-6, GR-14.9.20.4-8, FMT-14.9.20.2]
*> accept: [2002]
*> portable: unverified
*>---
      *> ISO §2023:14.9.20 — COBOL-2002 INITIALIZE phrases: WITH FILLER, {ALL|category-name} TO VALUE,
      *> THEN TO DEFAULT. Per-item precedence: TO VALUE (item's VALUE clause) > REPLACING > default.
      *> ⛔ `ALL TO VALUE` is spelled in full: §2023:14.9.20.2 draws {ALL | category-name} inside a BRACE and
      *> §2023:5.2.6.3 makes one of the two alternatives mandatory, so the bare `TO VALUE` this line used to
      *> carry is NOT conforming source (COBOL1981 today; kb/Work PB415). The .out is unchanged —
      *> ALL was always the meaning the omission was silently given.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INITPHRASE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GRP.
          05 A   PIC X(3) VALUE "AAA".
          05 B   PIC 9(3) VALUE 123.
          05 FILLER PIC X(2) VALUE "FF".
          05 C   PIC X(3).
          05 D   PIC 9(3).
       01 GRPR REDEFINES GRP PIC X(14).
       PROCEDURE DIVISION.
       MAIN.
           PERFORM MESSUP.
           INITIALIZE GRP ALL TO VALUE.
           DISPLAY "TV=[" A "][" B "][" C "][" D "]".
           PERFORM MESSUP.
           INITIALIZE GRP.
           DISPLAY "DF=[" A "][" B "][" C "][" D "]".
           PERFORM MESSUP.
           INITIALIZE GRP ALL TO VALUE THEN TO DEFAULT.
           DISPLAY "VD=[" A "][" B "][" C "][" D "]".
           PERFORM MESSUP.
           INITIALIZE GRP REPLACING NUMERIC DATA BY 7.
           DISPLAY "RP=[" A "][" B "][" C "][" D "]".
           MOVE "XXXXXXXXXXXXXX" TO GRPR.
           INITIALIZE GRP.
           DISPLAY "NOFILL=[" GRPR "]".
           MOVE "XXXXXXXXXXXXXX" TO GRPR.
           INITIALIZE GRP WITH FILLER.
           DISPLAY "FILL=[" GRPR "]".
           GOBACK.
       MESSUP.
           MOVE "ZZZ" TO A. MOVE 999 TO B.
           MOVE "QQQ" TO C. MOVE 555 TO D.
END PROGRAM INITPHRASE.
*>--- test
*> id: pb244_vlg_display_cell_element_tables
*> rules: [GR-14.9.11.4-7]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB244 - DISPLAY and FUNCTION LENGTH of a VARIABLE-LENGTH GROUP that
      *> lives in a CELL (an EXTERNAL record, an ADDRESS-OF-taken record) and holds a
      *> table whose ELEMENTS are variable-length groups: an OCCURS DEPENDING table,
      *> a dynamic-capacity table, and a dynamic-capacity table nested in another's
      *> element. This is the cell-backed twin of pb244_vlg_display_element_tables:
      *> the same source shapes, the same expected text, because one storage has one
      *> rendering whatever area holds it.
      *>
      *> 14.9.11.4 GR7: "If identifier-1 references a variable-length group, the
      *> format in which its contents are displayed is defined by the implementor"
      *> - docs/CONFORMANCE.md DOC-A.1-57: the members' images in declaration
      *> order, each dynamic-length item at its CURRENT content. 8.5.1.12.1: a
      *> group with "at least one dynamic-length elementary item ... as a
      *> subordinate item" is variable-length, and a table element above the item
      *> does not exempt it, so EVERY OCCURRENCE is a variable-length group of its
      *> own and contributes its own current image in occurrence order. How many
      *> occurrences: an OCCURS DEPENDING table uses "only that part of the table
      *> area that is specified by the value of the data item referenced by
      *> data-name-1" (13.18.38.4 GR8), a dynamic-capacity table its current
      *> capacity (8.5.1.9.1). 15.50.4 rule 7 and 15.14.4 rule 6 make LENGTH and
      *> BYTE-LENGTH of the group the sum of its parts, so each EQUALS the
      *> displayed width (A.1 item 57).
      *>
      *> EXPECTED VALUES, DERIVED (K = 2 unless a MOVE says otherwise):
      *>   A1 H "H" + D "abc" + P "pp" + (x,1) (yy,2)            = Habcppx1yy2   11
      *>   A2 the second occurrence alone: yy + 2                 = yy2            3
      *>   A3 the nested group SUB (P and the table)              = ppx1yy2
      *>   A4 K=3: the third occurrence (zzz,3) joins             = Habcppx1yy2zzz3 15
      *>   A5 K=1: only the first occurrence is used, BYTE-LENGTH = Habcppx1       8
      *>   B1 dynamic-capacity table, capacity 1: h + (q,1)       = hq1             3
      *>   B2 a reference to occurrence 3 creates 2 and 3 (8.5.1.9.3): occurrence 2
      *>      holds a dynamic-length item of length zero (8.6.4: with no VALUE
      *>      clause its length in its initial state is zero) and FX2 "2",
      *>      occurrence 3 (rr,3)                                 = hq12rr3         7
      *>      and the capacity register reads 3.
      *>   C1 D "dd", then occurrence 1 of TD: DD9 "q", the nested table's occurrence
      *>      (a,b), FX9 "1"; then K=2 occurrences of TE: ("ee", f g) ("e2", h)
      *>                                                          = ddqab1eefge2h  13
      *>   C2 K=1: only the first TE occurrence                   = ddqab1eefg     10
      *>   D1 ADDRESS OF the declared group (the cell is the pointer's storage):
      *>      h + (ab,1) (c,2)                                    = hab1c2          6
      *>   D2 KA=1                                                = hab1            4
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB244CEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 EXTERNAL.
       01 G1 EXTERNAL.
          05 H PIC X.
          05 D PIC X DYNAMIC LENGTH LIMIT 5.
          05 SUB.
             10 P PIC XX.
             10 TE OCCURS 1 TO 3 DEPENDING ON K.
                15 DD PIC X DYNAMIC LENGTH LIMIT 5.
                15 FX PIC X.
       01 G2 EXTERNAL.
          05 H2 PIC X.
          05 TD OCCURS DYNAMIC CAPACITY IN TDCAP FROM 1.
             10 DD2 PIC X DYNAMIC LENGTH LIMIT 5.
             10 FX2 PIC X.
       01 G3 EXTERNAL.
          05 D3 PIC X DYNAMIC LENGTH LIMIT 4.
          05 TD3 OCCURS DYNAMIC CAPACITY IN CAP3 FROM 1.
             10 DD9 PIC X DYNAMIC LENGTH LIMIT 5.
             10 INT3 OCCURS DYNAMIC CAPACITY IN CAPI FROM 1.
                15 DDI PIC X DYNAMIC LENGTH LIMIT 3.
                15 FXI PIC X.
             10 FX9 PIC X.
          05 TE3 OCCURS 1 TO 2 DEPENDING ON K.
             10 EDD PIC X DYNAMIC LENGTH LIMIT 5.
             10 EDT OCCURS DYNAMIC CAPACITY IN CAPE FROM 1.
                15 EFX PIC X.
       01 PA USAGE POINTER.
       01 KA PIC 9 VALUE 2.
       01 GA.
          05 HA PIC X VALUE "h".
          05 TA OCCURS 1 TO 3 DEPENDING ON KA.
             10 DA PIC X DYNAMIC LENGTH LIMIT 5.
             10 FA PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE 2 TO K
           MOVE "H" TO H
           MOVE "abc" TO D
           MOVE "pp" TO P
           MOVE "x" TO DD OF G1(1)
           MOVE "yy" TO DD OF G1(2)
           MOVE "zzz" TO DD OF G1(3)
           MOVE "1" TO FX OF G1(1)
           MOVE "2" TO FX OF G1(2)
           MOVE "3" TO FX OF G1(3)
           DISPLAY "A1=[" G1 "] " FUNCTION LENGTH(G1)
           DISPLAY "A2=[" TE OF G1(2) "] " FUNCTION LENGTH(TE OF G1(2))
           DISPLAY "A3=[" SUB OF G1 "]"
           MOVE 3 TO K
           DISPLAY "A4=[" G1 "] " FUNCTION LENGTH(G1)
           MOVE 1 TO K
           DISPLAY "A5=[" G1 "] " FUNCTION BYTE-LENGTH(G1)
           MOVE "h" TO H2
           MOVE "q" TO DD2(1)
           MOVE "1" TO FX2(1)
           DISPLAY "B1=[" G2 "] " FUNCTION LENGTH(G2)
           MOVE "rr" TO DD2(3)
           MOVE "2" TO FX2(2)
           MOVE "3" TO FX2(3)
           DISPLAY "B2=[" G2 "] " FUNCTION LENGTH(G2) " " TDCAP
           MOVE 2 TO K
           MOVE "dd" TO D3
           MOVE "q" TO DD9(1)
           MOVE "1" TO FX9(1)
           MOVE "a" TO DDI(1, 1)
           MOVE "b" TO FXI(1, 1)
           MOVE "ee" TO EDD(1)
           MOVE "f" TO EFX(1, 1)
           MOVE "g" TO EFX(1, 2)
           MOVE "e2" TO EDD(2)
           MOVE "h" TO EFX(2, 1)
           DISPLAY "C1=[" G3 "] " FUNCTION LENGTH(G3)
           MOVE 1 TO K
           DISPLAY "C2=[" G3 "] " FUNCTION LENGTH(G3)
           SET PA TO ADDRESS OF GA
           MOVE "ab" TO DA(1)
           MOVE "c" TO DA(2)
           MOVE "1" TO FA(1)
           MOVE "2" TO FA(2)
           DISPLAY "D1=[" GA "] " FUNCTION LENGTH(GA)
           MOVE 1 TO KA
           DISPLAY "D2=[" GA "] " FUNCTION LENGTH(GA)
           GOBACK.
END PROGRAM PB244CEL.
*>--- test
*> id: pb244_vlg_display_element_tables
*> rules: [GR-14.9.11.4-7]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB244 shape (b), the RUN-TIME MULTIPLICITY half - DISPLAY and
      *> FUNCTION LENGTH of a VARIABLE-LENGTH GROUP whose OCCURS DEPENDING or
      *> dynamic-capacity table has ELEMENTS that are themselves variable-length
      *> groups (a dynamic-length item inside each occurrence).
      *>
      *> 14.9.11.4 GR7: "If identifier-1 references a variable-length group, the
      *> format in which its contents are displayed is defined by the implementor"
      *> - docs/CONFORMANCE.md DOC-A.1-57: the members' images in declaration
      *> order, each dynamic-length item at its CURRENT content. 8.5.1.12.1: a
      *> group with "at least one dynamic-length elementary item ... as a
      *> subordinate item" is variable-length, and a table element above the item
      *> does not exempt it, so EVERY OCCURRENCE is a variable-length group of
      *> its own, contributing its own current image in occurrence order. How many
      *> occurrences: an OCCURS DEPENDING table uses "only that part of the table
      *> area that is specified by the value of the data item referenced by
      *> data-name-1" (13.18.38.4 GR8), a dynamic-capacity table its current
      *> capacity (8.5.1.9.1). 15.50.4 rule 7 and 15.14.4 rule 6 make LENGTH and
      *> BYTE-LENGTH of the group the sum of its parts, so each EQUALS the
      *> displayed width (A.1 item 57), with no exception.
      *>
      *> EXPECTED VALUES, DERIVED (K = 2 unless a MOVE says otherwise):
      *>   A1 H "H" + D "abc" + P "pp" + (x,1) (yy,2)            = Habcppx1yy2   11
      *>   A2 the second occurrence alone: yy + 2                 = yy2            3
      *>   A3 the nested group SUB (P and the table)              = ppx1yy2
      *>   A4 K=3: the third occurrence (zzz,3) joins             = Habcppx1yy2zzz3 15
      *>   A5 K=1: only the first occurrence is used, BYTE-LENGTH = Habcppx1       8
      *>   B1 a group that holds ONLY the table: h + (ab,1) (c,2) = hab1c2          6
      *>   C1 dynamic-capacity table, capacity 1: h + (q,1)       = hq1             3
      *>   C2 a reference to occurrence 3 creates 2 and 3 (8.5.1.9.3): occurrence 2
      *>      holds a dynamic-length item of length zero (8.6.4: with no VALUE
      *>      clause its length in its initial state is zero) and FX2 "2",
      *>      occurrence 3 (rr,3)
      *>                                                         = hq12rr3         7
      *>      and the capacity register reads 3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB244ELM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 K PIC 9 VALUE 2.
       01 G1.
          05 H PIC X VALUE "H".
          05 D PIC X DYNAMIC LENGTH LIMIT 5.
          05 SUB.
             10 P PIC XX VALUE "pp".
             10 TE OCCURS 1 TO 3 DEPENDING ON K.
                15 DD PIC X DYNAMIC LENGTH LIMIT 5.
                15 FX PIC X.
       01 G5.
          05 H5 PIC X VALUE "h".
          05 TE5 OCCURS 1 TO 3 DEPENDING ON K.
             10 DD5 PIC X DYNAMIC LENGTH LIMIT 5.
             10 FX5 PIC X.
       01 G2.
          05 H2 PIC X VALUE "h".
          05 TD OCCURS DYNAMIC CAPACITY IN TDCAP FROM 1.
             10 DD2 PIC X DYNAMIC LENGTH LIMIT 5.
             10 FX2 PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "abc" TO D
           MOVE "x" TO DD OF G1(1)
           MOVE "yy" TO DD OF G1(2)
           MOVE "zzz" TO DD OF G1(3)
           MOVE "1" TO FX OF G1(1)
           MOVE "2" TO FX OF G1(2)
           MOVE "3" TO FX OF G1(3)
           DISPLAY "A1=[" G1 "] " FUNCTION LENGTH(G1)
           DISPLAY "A2=[" TE OF G1(2) "] " FUNCTION LENGTH(TE OF G1(2))
           DISPLAY "A3=[" SUB OF G1 "]"
           MOVE 3 TO K
           DISPLAY "A4=[" G1 "] " FUNCTION LENGTH(G1)
           MOVE 1 TO K
           DISPLAY "A5=[" G1 "] " FUNCTION BYTE-LENGTH(G1)
           MOVE 2 TO K
           MOVE "ab" TO DD5(1)
           MOVE "c" TO DD5(2)
           MOVE "1" TO FX5(1)
           MOVE "2" TO FX5(2)
           DISPLAY "B1=[" G5 "] " FUNCTION LENGTH(G5)
           MOVE "q" TO DD2(1)
           MOVE "1" TO FX2(1)
           DISPLAY "C1=[" G2 "] " FUNCTION LENGTH(G2)
           MOVE "rr" TO DD2(3)
           MOVE "2" TO FX2(2)
           MOVE "3" TO FX2(3)
           DISPLAY "C2=[" G2 "] " FUNCTION LENGTH(G2) " " TDCAP
           GOBACK.
END PROGRAM PB244ELM.
*>--- test
*> id: pb3358_vlg_display_reference_leaf
*> rules: [GR-14.9.11.4-7, DOC-A.1-57, DOC-A.1-214]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB3358 - DISPLAY and FUNCTION LENGTH of a STRONGLY-TYPED VARIABLE-LENGTH GROUP that holds an
      *> object-reference leaf, in every shape a variable-length group takes.
      *>
      *> ISO 1989:2023 14.9.11.4 GR7: "If identifier-1 references a variable-length group, the format in which its
      *> contents are displayed is defined by the implementor." The implementor's format is docs/CONFORMANCE.md
      *> DOC-A.1-57: the members' images concatenated in declaration order, each dynamic member at its CURRENT
      *> extent. 13.18.60.3 SR14 admits an object reference as an elementary item subordinate to a type declaration
      *> with the STRONG phrase, so a variable-length group can hold one; its 8 positions are the D-SLOT placeholder
      *> of DOC-A.1-214 - EIGHT SPACES, never the reference - exactly as in a fixed-length group (DOC-A.1-56).
      *> 15.50.4 rule 7: FUNCTION LENGTH of a variable-length group is the sum of its members' current extents, the
      *> reference counting its 8 positions (13.18.60.4 GR22 a), so LENGTH equals the displayed width.
      *> Before the fix every DISPLAY below compiled clean and aborted at run time with the Tier-C
      *> "pointer/object-class leaf" refusal.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE DETERMINATION - NOT FROM A RUN (S8 = the 8-space placeholder):
      *>   G1  A "hello" + 3 refs (24) + N "5"                          width 5 + 24 + 1      = 30
      *>   G2  A "ab" + CNT "2" + two ODO occurrences (EA + S8)         width 2 + 1 + 2 x 10  = 23
      *>   G3  A "cd" + two dynamic-capacity occurrences (EA + S8)      width 2 + 2 x 10      = 22
      *>   G4  A "ef" + 2 refs (16)                                     width 2 + 16          = 18
      *>   G5  Q1 "z" + two fixed occurrences (own dynamic WA + S8)     width 1 + 9 + 10      = 20
      *>   G6  Q1 "z" + CNT6 "2" + two ODO occurrences of variable-length elements  1 + 1 + 9 + 10 = 21
      *>   G7  Q1 "w" + two dynamic-capacity occurrences of variable-length elements 1 + 9 + 10     = 20
      *>   GD  A "abc" + a nested FIXED strong group (EA "xy" + S8) + DN "07"   width 3 + 10 + 2    = 15
      *>   E5/E6/E7 one occurrence of G5/G6/G7 (itself a variable-length group)  10 / 9 / 10
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3358A.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3358C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TE IS TYPEDEF STRONG.
          05 EA PIC X(2).
          05 ER USAGE OBJECT REFERENCE PB3358C.
       01 TW IS TYPEDEF STRONG.
          05 WA PIC X DYNAMIC LENGTH LIMIT IS 4.
          05 WR USAGE OBJECT REFERENCE PB3358C.
       01 T1 IS TYPEDEF STRONG.
          05 A PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 RT USAGE OBJECT REFERENCE PB3358C OCCURS 3.
          05 N PIC 9.
       01 G1 TYPE T1.
       01 T2 IS TYPEDEF STRONG.
          05 A PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 CNT PIC 9.
          05 EL TYPE TE OCCURS 1 TO 3 DEPENDING ON CNT.
       01 G2 TYPE T2.
       01 T3 IS TYPEDEF STRONG.
          05 A PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 DT TYPE TE OCCURS DYNAMIC CAPACITY IN CAP.
       01 G3 TYPE T3.
       01 T4 IS TYPEDEF STRONG.
          05 A PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 DR USAGE OBJECT REFERENCE PB3358C OCCURS 2.
       01 G4 TYPE T4.
       01 T5 IS TYPEDEF STRONG.
          05 Q1 PIC X.
          05 FT TYPE TW OCCURS 2.
       01 G5 TYPE T5.
       01 T6 IS TYPEDEF STRONG.
          05 Q1 PIC X.
          05 CNT6 PIC 9.
          05 OT TYPE TW OCCURS 1 TO 3 DEPENDING ON CNT6.
       01 G6 TYPE T6.
       01 T7 IS TYPEDEF STRONG.
          05 Q1 PIC X.
          05 DTW TYPE TW OCCURS DYNAMIC CAPACITY IN CAP7.
       01 G7 TYPE T7.
       01 TD IS TYPEDEF STRONG.
          05 DA PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 DF TYPE TE.
          05 DN PIC 9(2).
       01 GD TYPE TD.
       01 WS-L PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "hello" TO A OF G1
           MOVE 5 TO N OF G1
           DISPLAY "G1=[" G1 "]"
           MOVE FUNCTION LENGTH (G1) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "ab" TO A OF G2
           MOVE 2 TO CNT OF G2
           MOVE "x1" TO EA OF EL OF G2 (1)
           MOVE "x2" TO EA OF EL OF G2 (2)
           DISPLAY "G2=[" G2 "]"
           MOVE FUNCTION LENGTH (G2) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "cd" TO A OF G3
           MOVE "y1" TO EA OF DT OF G3 (1)
           MOVE "y2" TO EA OF DT OF G3 (2)
           DISPLAY "G3=[" G3 "]"
           MOVE FUNCTION LENGTH (G3) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "ef" TO A OF G4
           DISPLAY "G4=[" G4 "]"
           MOVE FUNCTION LENGTH (G4) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "z" TO Q1 OF G5
           MOVE "p" TO WA OF FT OF G5 (1)
           MOVE "qq" TO WA OF FT OF G5 (2)
           DISPLAY "G5=[" G5 "]"
           MOVE FUNCTION LENGTH (G5) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "z" TO Q1 OF G6
           MOVE 2 TO CNT6 OF G6
           MOVE "p" TO WA OF OT OF G6 (1)
           MOVE "qq" TO WA OF OT OF G6 (2)
           DISPLAY "G6=[" G6 "]"
           MOVE FUNCTION LENGTH (G6) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "w" TO Q1 OF G7
           MOVE "m" TO WA OF DTW OF G7 (1)
           MOVE "nn" TO WA OF DTW OF G7 (2)
           DISPLAY "G7=[" G7 "]"
           MOVE FUNCTION LENGTH (G7) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "abc" TO DA OF GD
           MOVE "xy" TO EA OF DF OF GD
           MOVE 7 TO DN OF GD
           DISPLAY "GD=[" GD "]"
           MOVE FUNCTION BYTE-LENGTH (GD) TO WS-L
           DISPLAY "LEN " WS-L
           DISPLAY "E5=[" FT OF G5 (2) "]"
           MOVE FUNCTION LENGTH (FT OF G5 (2)) TO WS-L
           DISPLAY "LEN " WS-L
           DISPLAY "E6=[" OT OF G6 (1) "]"
           MOVE FUNCTION LENGTH (OT OF G6 (1)) TO WS-L
           DISPLAY "LEN " WS-L
           DISPLAY "E7=[" DTW OF G7 (2) "]"
           MOVE FUNCTION LENGTH (DTW OF G7 (2)) TO WS-L
           DISPLAY "LEN " WS-L
           GOBACK.
       END PROGRAM PB3358A.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3358C.
       OBJECT.
       END OBJECT.
       END CLASS PB3358C.
*>--- test
*> id: pb3358_vlg_display_reference_leaf_cell
*> rules: [GR-14.9.11.4-7, DOC-A.1-57, DOC-A.1-214]
*> accept: [2023]
*> portable: unverified
*>---
      *> kb/Work PB3358 - the CELL-BACKED twin of pb3358_vlg_display_reference_leaf: DISPLAY and FUNCTION LENGTH of
      *> a strongly-typed VARIABLE-LENGTH GROUP that lives in a cell (an EXTERNAL record, an ADDRESS-OF-taken record)
      *> and holds an object-reference leaf.
      *>
      *> ISO 1989:2023 14.9.11.4 GR7: "If identifier-1 references a variable-length group, the format in which its
      *> contents are displayed is defined by the implementor." DOC-A.1-57: the cell composes the same format a
      *> declared group does, and the reference's 8 positions of the cell's fixed run are the D-SLOT placeholder of
      *> DOC-A.1-214 - EIGHT SPACES (S8) - the characters a declared group shows (DOC-A.1-56). The strong type of an
      *> EXTERNAL record is itself external (13.18.22.3 SR5; a COBOL-2023 feature), so its table elements are described inline.
      *> Before the fix each DISPLAY compiled clean and aborted at run time with the Tier-C "pointer/object-class
      *> leaf" refusal.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE DETERMINATION - NOT FROM A RUN:
      *>   X1  EXTERNAL  A "hello" + 3 refs (24) + N "5"                       width 5 + 24 + 1      = 30
      *>   X2  EXTERNAL  A "ab" + CNT "2" + two ODO occurrences (EA + S8)      width 2 + 1 + 2 x 10  = 23
      *>   X3  EXTERNAL  A "cd" + two dynamic-capacity occurrences (EA + S8)   width 2 + 2 x 10      = 22
      *>   X5  EXTERNAL  Q1 "z" + two fixed occurrences (own dynamic WA + S8)  width 1 + 9 + 10      = 20
      *>   X6  EXTERNAL  Q1 "z" + CNT6 "2" + two ODO occurrences of variable-length elements  1 + 1 + 9 + 10 = 21
      *>   X7  EXTERNAL  Q1 "w" + two dynamic-capacity occurrences of variable-length elements 1 + 9 + 10     = 20
      *>   AG  the ADDRESS OF a declared group   A "adr" + one ref (S8) + N "05"                  3 + 8 + 2 = 13
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3358B.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           CLASS PB3358D.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 T1 IS TYPEDEF STRONG EXTERNAL.
          05 A PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 RT USAGE OBJECT REFERENCE PB3358D OCCURS 3.
          05 N PIC 9.
       01 X1 TYPE T1 EXTERNAL.
       01 T2 IS TYPEDEF STRONG EXTERNAL.
          05 A PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 CNT PIC 9.
          05 EL OCCURS 1 TO 3 DEPENDING ON CNT.
             10 EA PIC X(2).
             10 ER USAGE OBJECT REFERENCE PB3358D.
       01 X2 TYPE T2 EXTERNAL.
       01 T3 IS TYPEDEF STRONG EXTERNAL.
          05 A PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 DT OCCURS DYNAMIC CAPACITY IN CAP.
             10 EA PIC X(2).
             10 ER USAGE OBJECT REFERENCE PB3358D.
       01 X3 TYPE T3 EXTERNAL.
       01 T5 IS TYPEDEF STRONG EXTERNAL.
          05 Q1 PIC X.
          05 FT OCCURS 2.
             10 WA PIC X DYNAMIC LENGTH LIMIT IS 4.
             10 WR USAGE OBJECT REFERENCE PB3358D.
       01 X5 TYPE T5 EXTERNAL.
       01 T6 IS TYPEDEF STRONG EXTERNAL.
          05 Q1 PIC X.
          05 CNT6 PIC 9.
          05 OT OCCURS 1 TO 3 DEPENDING ON CNT6.
             10 WA PIC X DYNAMIC LENGTH LIMIT IS 4.
             10 WR USAGE OBJECT REFERENCE PB3358D.
       01 X6 TYPE T6 EXTERNAL.
       01 T7 IS TYPEDEF STRONG EXTERNAL.
          05 Q1 PIC X.
          05 DTW OCCURS DYNAMIC CAPACITY IN CAP7.
             10 WA PIC X DYNAMIC LENGTH LIMIT IS 4.
             10 WR USAGE OBJECT REFERENCE PB3358D.
       01 X7 TYPE T7 EXTERNAL.
       01 TG IS TYPEDEF STRONG.
          05 GA PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 GR USAGE OBJECT REFERENCE PB3358D.
          05 GN PIC 9(2).
       01 TPT IS TYPEDEF USAGE POINTER TO TG.
       01 PA TYPE TPT.
       01 AG TYPE TG.
       01 WS-L PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "hello" TO A OF X1
           MOVE 5 TO N OF X1
           DISPLAY "X1=[" X1 "]"
           MOVE FUNCTION LENGTH (X1) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "ab" TO A OF X2
           MOVE 2 TO CNT OF X2
           MOVE "x1" TO EA OF EL OF X2 (1)
           MOVE "x2" TO EA OF EL OF X2 (2)
           DISPLAY "X2=[" X2 "]"
           MOVE FUNCTION LENGTH (X2) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "cd" TO A OF X3
           MOVE "y1" TO EA OF DT OF X3 (1)
           MOVE "y2" TO EA OF DT OF X3 (2)
           DISPLAY "X3=[" X3 "]"
           MOVE FUNCTION LENGTH (X3) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "z" TO Q1 OF X5
           MOVE "p" TO WA OF FT OF X5 (1)
           MOVE "qq" TO WA OF FT OF X5 (2)
           DISPLAY "X5=[" X5 "]"
           MOVE FUNCTION LENGTH (X5) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "z" TO Q1 OF X6
           MOVE 2 TO CNT6 OF X6
           MOVE "p" TO WA OF OT OF X6 (1)
           MOVE "qq" TO WA OF OT OF X6 (2)
           DISPLAY "X6=[" X6 "]"
           MOVE FUNCTION LENGTH (X6) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "w" TO Q1 OF X7
           MOVE "m" TO WA OF DTW OF X7 (1)
           MOVE "nn" TO WA OF DTW OF X7 (2)
           DISPLAY "X7=[" X7 "]"
           MOVE FUNCTION LENGTH (X7) TO WS-L
           DISPLAY "LEN " WS-L
           SET PA TO ADDRESS OF AG
           MOVE "adr" TO GA OF AG
           MOVE 5 TO GN OF AG
           DISPLAY "AG=[" AG "]"
           MOVE FUNCTION BYTE-LENGTH (AG) TO WS-L
           DISPLAY "LEN " WS-L
           GOBACK.
       END PROGRAM PB3358B.

       IDENTIFICATION DIVISION.
       CLASS-ID. PB3358D.
       OBJECT.
       END OBJECT.
       END CLASS PB3358D.
*>--- test
*> id: pb3358_vlg_display_pointer_leaf
*> rules: [GR-14.9.11.4-7, DOC-A.1-57, DOC-A.1-216]
*> accept: [2014]
*> portable: unverified
*>---
      *> kb/Work PB3358 - DISPLAY and FUNCTION LENGTH of a STRONGLY-TYPED VARIABLE-LENGTH GROUP that holds POINTER
      *> and PROGRAM-POINTER leaves.
      *>
      *> ISO 1989:2023 14.9.11.4 GR7: "If identifier-1 references a variable-length group, the format in which its
      *> contents are displayed is defined by the implementor." DOC-A.1-57 makes it the members' images in
      *> declaration order at their current extents; 13.18.60.3 SR14 admits a pointer as an elementary item
      *> subordinate to a type declaration with the STRONG phrase; and a pointer's 8 storage positions hold the
      *> image DOC-A.1-216 defines - NULL of every category is eight X"00" - the characters a fixed-length group
      *> shows (DOC-A.1-56). 15.50.4 rule 7: FUNCTION LENGTH is the sum of the members' current extents.
      *>
      *> EVERY BYTE THIS GOLDEN PINS IS PRINTABLE (NulByteDriftTests): a pointer's image always holds X"00"
      *> positions (NULL is eight of them, and an address token's high-order positions are zero too), so the
      *> DISPLAYs here show each group at an extent where its pointer table has NO occurrence, while FUNCTION
      *> LENGTH counts each pointer's 8 positions at a non-zero extent. The pointer positions' own characters (the
      *> NULL image inside the displayed group) are pinned byte for byte by
      *> tests/WiseOwl.Cobol.Tests.Conformance/VariableLengthGroupPointerImageTests.cs, which can spell them.
      *> Before the fix every DISPLAY below compiled clean and aborted at run time with the Tier-C
      *> "pointer/object-class leaf" refusal (the gate is the group's declared shape, not its current extent), and
      *> a dynamic-capacity table of pointers (WS-H) then failed the backend compile.
      *>
      *> EXPECTED OUTPUT, DERIVED FROM THE DETERMINATION - NOT FROM A RUN:
      *>   [hello050]   WS-G: TA "hello" + TN "05" + TC "0" + no TP occurrence. TC is in the group and DISPLAY
      *>                sends it, so the table is used to TC's value (13.18.38.4 GR8 b; 13.18.38.3 SR16 admits
      *>                the minimum zero)
      *>   LEN 0008     5 + 2 + 1
      *>   LEN 0024     TC = 2: 5 + 2 + 1 + 2 x 8
      *>   LEN 0031     WS-F: TA "hello" + TP (8) + two program-pointer occurrences (16) + TN "05": 5 + 8 + 16 + 2
      *>   [ab]         WS-H: HA empty + no HQ occurrence (a dynamic-capacity table with no FROM phrase and no
      *>                VALUE starts at capacity zero, 8.5.1.9.1 item 3) + HB "ab"
      *>   LEN 0002     0 + 0 + 2
      *>   LEN 0018     after SET HQ (1) and HQ (2) TO NULL, the capacity is 2 (8.5.1.9.3): 0 + 2 x 8 + 2
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3358E.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TG IS TYPEDEF STRONG.
          05 TA PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 TN PIC 9(2).
          05 TC PIC 9.
          05 TP USAGE POINTER OCCURS 0 TO 3 DEPENDING ON TC.
       01 WS-G TYPE TG.
       01 TF IS TYPEDEF STRONG.
          05 TA PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 TP USAGE POINTER.
          05 TQ USAGE PROGRAM-POINTER OCCURS 2.
          05 TN PIC 9(2).
       01 WS-F TYPE TF.
       01 TH IS TYPEDEF STRONG.
          05 HA PIC X DYNAMIC LENGTH LIMIT IS 10.
          05 HQ USAGE PROGRAM-POINTER OCCURS DYNAMIC CAPACITY IN HCAP.
          05 HB PIC X(2).
       01 WS-H TYPE TH.
       01 WS-L PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "hello" TO TA OF WS-G
           MOVE 5 TO TN OF WS-G
           MOVE 0 TO TC OF WS-G
           DISPLAY "[" WS-G "]"
           MOVE FUNCTION LENGTH (WS-G) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE 2 TO TC OF WS-G
           MOVE FUNCTION LENGTH (WS-G) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "hello" TO TA OF WS-F
           MOVE 5 TO TN OF WS-F
           MOVE FUNCTION LENGTH (WS-F) TO WS-L
           DISPLAY "LEN " WS-L
           MOVE "ab" TO HB OF WS-H
           DISPLAY "[" WS-H "]"
           MOVE FUNCTION BYTE-LENGTH (WS-H) TO WS-L
           DISPLAY "LEN " WS-L
           SET HQ OF WS-H (1) TO NULL
           SET HQ OF WS-H (2) TO NULL
           MOVE FUNCTION BYTE-LENGTH (WS-H) TO WS-L
           DISPLAY "LEN " WS-L
           GOBACK.
       END PROGRAM PB3358E.
