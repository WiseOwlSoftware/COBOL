      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-VI_6_10_2
      *> rules: [1985-FMT-VI.6.10.2]
      *> accept: [85]
      *>---
      *> §1985:VI.6.10.2 (THE DISPLAY STATEMENT). An output test: the
      *> program must translate and run at 85 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPTEST.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(3) VALUE "ABC".
       PROCEDURE DIVISION.
       P1.
           DISPLAY WS-A "DEF" WS-A.
           EXIT PROGRAM.
       END PROGRAM DISPTEST.
      *>--- test
      *> id: g85_bf13_03
      *> rules: [1985-GR-VI.6.10.4-1, 1985-GR-VI.6.10.4-4, 1985-GR-VI.6.10.4-9]
      *> accept: [85]
      *>---
      *> §1985:VI.6.10.4 GR1 - the operands are transferred in the order
      *> listed (line 1: literal, item, literal, item, literal).
      *> §1985:VI.6.10.4 GR4 - the console receives a 5-character item
      *> whole, trailing spaces included (line 2: [AB   ]).
      *> §1985:VI.6.10.4 GR9 - without WITH NO ADVANCING the device is
      *> reset to the start of the next line after the last operand:
      *> every DISPLAY here begins a new line, and the one after the
      *> NO ADVANCING pair (XY) starts on its own line again.
      *> A leg fails if operands are reordered or separated, if trailing
      *> spaces are trimmed, or if two DISPLAYs share a line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85BF1303.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A                 PIC X(3) VALUE "ABC".
       01  W-N                 PIC 9(4) VALUE 42.
       01  W-B                 PIC X(5) VALUE "AB".
       01  W-N-E PIC ZZZ9.
       PROCEDURE DIVISION.
       P-MAIN.
           MOVE W-N TO W-N-E
           DISPLAY "<" W-A ">" W-N-E "<".
           DISPLAY "[" W-B "]".
           DISPLAY W-A.
           DISPLAY "X" WITH NO ADVANCING.
           DISPLAY "Y".
           DISPLAY "END".
           EXIT PROGRAM.
       END PROGRAM G85BF1303.
      *>--- test
      *> id: w85_l1_display_transfer_size
      *> rules: [1985-GR-VI.6.10.4-2, 1985-GR-VI.6.10.4-5]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of l1_display_transfer_size,
      *>   whose rows are the later editions' successors of the
      *>   1985 rows named in `rules`.
      *>   §1985:VI.6.10.4 GR2 "The implementor will define, for
      *>     each hardware device, the size of a data transfer."
      *>   §1985:VI.6.10.4 GR5 "If a hardware device is not
      *>     capable of receiving data of the same size"
      *> ISO §2023:14.9.11.4 GR2 DISPLAY statement — the implementor-defined SIZE OF A DATA TRANSFER (Annex A.1
      *> item 58, docs/CONFORMANCE.md#DOC-A.1-58).
      *>   python scripts/spec/cite.py --check 14.9.11.4 "The implementor shall define, for each device, the size
      *>   of a data transfer."  ->  OK  §2023:14.9.11.4 GR2
      *>
      *> THE DETERMINATION UNDER TEST (row 58): **Unbounded.** The standard display device is a byte stream and
      *> imposes no transfer size, so GR4's arm is ALWAYS the one taken and GR5's splitting arm is unreachable:
      *>   python scripts/spec/cite.py --check 14.9.11.4 "If the device is capable of receiving data of the same
      *>   size as the data item being transferred, then the data item is transferred."  ->  OK  §2023:14.9.11.4 GR4
      *>   python scripts/spec/cite.py --check 14.9.11.4 "the data beginning with the leftmost character is
      *>   stored aligned to the left in the receiving device"  ->  OK  §2023:14.9.11.4 GR5a
      *> GR5 a) is what a BOUNDED transfer size would do: an operand larger than one transfer is stored in
      *> pieces, "and the remaining data is then transferred according to General rules 4 and 5" — a second
      *> transfer, and on a line device a second LINE, because GR10 only resets the positioning after the LAST
      *> operand. So the observable of "unbounded" is: however large the sending item, ONE line comes out.
      *>
      *>   line 1  ⛔ THE MEASUREMENT. 2,000 character positions in ONE DISPLAY, emitted as ONE line. Every
      *>           device transfer size a terminal or print device has ever had (80, 120, 132, 256, 512, 1024)
      *>           is smaller than this operand, so any of them would fold it into 2 or more lines under GR5 a)
      *>           and the byte comparison would fail. The content is `ALL "0123456789"`, which fills the
      *>           2,000-position receiver with exactly 200 repetitions — §2023:8.3.3.6.4 GR2, the fixed-length
      *>           association arm ("the string of characters is repeated character by character until the
      *>           size of the resultant string is greater than or equal to the number of character positions
      *>           in the associated data item ... then truncated from the right"); GR3 governs only when the
      *>           length is NOT specified by the context, which a PIC X(2000) receiver specifies. The
      *>           repeated literal makes a fold at ANY column visible, not merely one at a multiple of ten.
      *>   line 2  GR6, the multi-operand sending item: "the size of the sending item is the sum of the sizes
      *>           associated with the operands, and the values of the operands are transferred in the sequence
      *>           in which the operands are encountered WITHOUT MODIFYING THE POSITIONING OF THE DEVICE between
      *>           the successive operands".
      *>           python scripts/spec/cite.py --check 14.9.11.4 "the size of the sending item is the sum of the
      *>           sizes associated with the operands"  ->  OK  §2023:14.9.11.4 GR6
      *>           FIVE operands totalling 1 + 5 + 2 + 5 + 1 = 14 positions come out as fourteen contiguous
      *>           characters on one line, with no separator and no repositioning: [ABCDE][ABCDE].
      *>   line 3  the run continued; nothing about the long transfer was diagnosed or truncated.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSPXFR85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIG PIC X(2000).
       01 MID PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
       MAIN.
           MOVE ALL "0123456789" TO BIG
           DISPLAY BIG
           DISPLAY "[" MID "][" MID "]"
           DISPLAY "TAIL=SEEN"
           EXIT PROGRAM.
       END PROGRAM L1DSPXFR85.
      *>--- test
      *> id: w85_ca3_figurative_display_pcs
      *> rules: [1985-GR-VI.6.10.4-6]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of
      *>   ca3_figurative_display_pcs, whose rows are the later
      *>   editions' successors of the 1985 rows named in `rules`.
      *>   §1985:VI.6.10.4 GR6 "When a DISPLAY statement contains
      *>     more than one operand, the size of the sending"
      *> CA3 (CONFORMANCE-FIX-QUEUE): when HIGH-VALUE / LOW-VALUE is referenced at runtime (DISPLAY included, ISO
      *> §2023:8.3.3.6.4 GR6/GR7 + NOTE 2) it is the character with the highest / lowest ordinal position in the runtime
      *> alphanumeric PROGRAM COLLATING SEQUENCE — NOT the native pin. Under ALPHABET AL (Z..A occupy the first 26
      *> positions) the LOWEST position is 'Z', so LOW-VALUE = 'Z'. A MOVE of the figurative already threaded the
      *> PCS (WS = 'Z'); DISPLAY of the BARE figurative ignored it and emitted the native pin X"00" — a GR6/GR7
      *> divergence and an internal inconsistency with the MOVE path. Both paths now agree ('Z').
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CA385.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. XX PROGRAM COLLATING SEQUENCE AL.
       SPECIAL-NAMES. ALPHABET AL IS "ZYXWVUTSRQPONMLKJIHGFEDCBA".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X.
       PROCEDURE DIVISION.
       MAIN.
           MOVE LOW-VALUE TO WS-X
           DISPLAY "MOVED=" WS-X
           DISPLAY "BARE=" LOW-VALUE
           EXIT PROGRAM.
       END PROGRAM CA385.
      *>--- test
      *> id: g85_f13_01
      *> rules: [1985-GR-VI.6.10.4-7]
      *> accept: [85]
      *> portable: unverified
      *>---
      *> kb/Work PB6904: NOT PORTABLE. The test DISPLAYs UPON a
      *> mnemonic-name, a hardware device the implementor defines ("The
      *> implementor will define, for each hardware device, the size of
      *> a data transfer", §1985:VI.6.10.4 GR2), not the standard
      *> display device. No portable program observes the expected
      *> lines, so the test stays out of the portable suite and WiseOwl
      *> alone runs it.
      *> §1985:VI.6.10.4 GR7 - a DISPLAY with no UPON phrase uses the
      *> implementor's standard display device. WiseOwl COBOL's device
      *> is standard output (docs/conformance/7/DOC-A.1-59.md), the
      *> stream the harness compares. SYSOUT names that same device and
      *> SYSERR names standard error, a different one.
      *> Why each leg can fail: the three lines with no UPON phrase and
      *> the SYSOUT line must appear in order; the SYSERR line must NOT
      *> appear, so an implementation that sent a DISPLAY without UPON
      *> anywhere but the standard device, or sent every device to one
      *> stream, prints a different file.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F1301.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYSOUT IS OUT-DEV
           SYSERR IS ERR-DEV.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-A PIC X(4) VALUE "ITEM".
       PROCEDURE DIVISION.
       P1.
           DISPLAY "NOUPON=STDOUT".
           DISPLAY "SYSOUT=STDOUT" UPON OUT-DEV.
           DISPLAY "SYSERR=NOTSTDOUT" UPON ERR-DEV.
           DISPLAY "NOUPON " WS-A.
           DISPLAY "TAIL=SEEN".
           EXIT PROGRAM.
       END PROGRAM G85F1301.
      *>--- test
      *> id: w85_l1_display_no_advancing
      *> rules: [1985-GR-VI.6.10.4-8]
      *> accept: [85]
      *>---
      *> 85-only witness (kb/Work PB4696): the program and its
      *>   expected output are those of l1_display_no_advancing,
      *>   whose rows are the later editions' successors of the
      *>   1985 rows named in `rules`.
      *>   §1985:VI.6.10.4 GR8 "║If the WITH NO ADVANCING phrase
      *>     is specified, then the positioning of the hardware"
      *> ISO 14.9.11.4 GR9 - "If the WITH NO ADVANCING phrase is
      *> specified, then the positioning of the device shall not be
      *> reset to the next line or changed in any other way following
      *> the display of the last operand. If the device is capable of
      *> positioning to a specific character position, it will remain
      *> positioned at the character position immediately following the
      *> last character of the last operand displayed."
      *> The standard display device here (GR8) is a character stream,
      *> so "the character position immediately following the last
      *> character" is observable as WHERE THE NEXT DISPLAY LANDS.
      *> Line 1 chains three displays, the first two WITH NO ADVANCING:
      *> no reset happens between them, so ABCDEF is one line; the
      *> third carries no phrase and therefore resets to the leftmost
      *> position of the next line (GR10), which is what makes GH a
      *> separate line and the ABSENCE of a reset in GR9 visible.
      *> Line 3 pins "the LAST character of the LAST operand": with two
      *> operands (GR6 - transferred in sequence "without modifying the
      *> positioning of the device between the successive operands")
      *> the resting position is after the last character of the
      *> four-character field WS-X, pad spaces included, so ">" lands
      *> in column 6, not column 4.
      *> Line 4 writes the phrase without the optional word WITH (the
      *> Format 1 diagram underlines NO and ADVANCING but not WITH), so
      *> it is the same phrase and the same GR9 behaviour.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1DSP0185.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-X PIC X(4) VALUE "PQ".
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "AB" WITH NO ADVANCING
           DISPLAY "CD" WITH NO ADVANCING
           DISPLAY "EF"
           DISPLAY "GH"
           DISPLAY "<" WS-X WITH NO ADVANCING
           DISPLAY ">"
           DISPLAY "IJ" NO ADVANCING
           DISPLAY "KL"
           EXIT PROGRAM.
       END PROGRAM L1DSP0185.
      *>--- test
      *> id: 1985-SR-VI_6_10_3-1
      *> rules: [1985-SR-VI.6.10.3-1]
      *> portable: unverified
      *>---
      *> §1985:VI.6.10.3 SR1 (THE DISPLAY STATEMENT). A refusal: the
      *> rule forbids line 8 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0817 there; a compiler that accepts it
      *> fails. Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DISPUPON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DEV PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "HELLO" UPON WS-DEV.
           STOP RUN.
      *>--- test
      *> id: 1985-SR-VI_6_10_3-2
      *> rules: [1985-SR-VI.6.10.3-2]
      *> portable: unverified
      *>---
      *> §1985:VI.6.10.3 SR2 (THE DISPLAY STATEMENT). A refusal: the
      *> rule forbids line 5 of the program below, and WiseOwl refuses
      *> it at 85 with COBOL0900 there; a compiler that accepts it
      *> fails. Placed from written and run by the 1985 audit's drafts
      *> pass (a draft that mismatched on an older build, re-run to
      *> MATCH with its expectation unchanged, witnesses-85g) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DSPLIT.
       PROCEDURE DIVISION.
       P1.
           DISPLAY 1.5
           STOP RUN.
