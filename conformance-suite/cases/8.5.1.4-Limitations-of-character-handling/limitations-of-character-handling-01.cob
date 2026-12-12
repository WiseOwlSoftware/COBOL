      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: l1c05_composite_sequence_positions
      *> rules: [GR-8.5.1.4-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.5.1.4 GR1 — a base character and its combining
      *>   character are each one character position
      *> Rule: "The non-combining character and the following combining
      *>   characters of a composite sequence defined in ISO/IEC 10646
      *>   are each treated as a single character position."
      *> cite.py --check 8.5.1.4 "The non-combining character and the
      *>   following combining characters of a composite sequence
      *>   defined in ISO/IEC 10646 are each treated as a single
      *>   character position." -> OK  §2023:8.5.1.4 GR1  (Limitations of
      *>   character handling)
      *> cite.py --check 8.5.1.4 "The following processing limitations
      *>   shall apply when ISO/IEC 10646 is chosen as a computer's
      *>   coded character set" -> OK  §2023:8.5.1.4   (Limitations of
      *>   character handling)
      *> The national set is UTF-16 of ISO/IEC 10646
      *>   (docs/CONFORMANCE.md DOC-A.1-188), so the rule applies.
      *>   NX"00650301" is U+0065 e followed by U+0301 COMBINING ACUTE
      *>   ACCENT: one composite sequence, TWO character positions.
      *> Derivation:
      *>   FUNCTION LENGTH of the literal = 2 (not 1)      -> "LEN=2"
      *>   PIC N(3) VALUE it: position 1 is U+0065        -> "P1=BASE"
      *>     position 2 is U+0301 alone                   -> "P2=MARK"
      *>     position 3 is the space fill                 -> "P3=SPACE"
      *>   INSPECT FOR CHARACTERS BEFORE INITIAL space = 2 -> "CNT=2"
      *>   MOVE it to PIC N(1): right truncation keeps the base only ->
      *>     "TRUNC=BASE"
      *>   FUNCTION REVERSE of it = U+0301 then U+0065    -> "REV=SPLIT"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05L.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N3  PIC N(3) VALUE NX"00650301".
       01 W-N1  PIC N(1).
       01 W-N2  PIC N(2).
       01 W-CNT PIC 9 VALUE 0.
       01 W-LEN PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(NX"00650301") TO W-LEN.
           DISPLAY "LEN=" W-LEN.
           IF W-N3(1:1) = NX"0065"
               DISPLAY "P1=BASE"
           ELSE
               DISPLAY "P1=OTHER"
           END-IF.
           IF W-N3(2:1) = NX"0301"
               DISPLAY "P2=MARK"
           ELSE
               DISPLAY "P2=OTHER"
           END-IF.
           IF W-N3(3:1) = NX"0020"
               DISPLAY "P3=SPACE"
           ELSE
               DISPLAY "P3=OTHER"
           END-IF.
           INSPECT W-N3 TALLYING W-CNT
               FOR CHARACTERS BEFORE INITIAL NX"0020".
           DISPLAY "CNT=" W-CNT.
           MOVE NX"00650301" TO W-N1.
           IF W-N1 = NX"0065"
               DISPLAY "TRUNC=BASE"
           ELSE
               DISPLAY "TRUNC=OTHER"
           END-IF.
           MOVE FUNCTION REVERSE(NX"00650301") TO W-N2.
           IF W-N2 = NX"03010065"
               DISPLAY "REV=SPLIT"
           ELSE
               DISPLAY "REV=OTHER"
           END-IF.
           GOBACK.
       END PROGRAM L1C05L.
      *>--- test
      *> id: l1c05_surrogate_halves_positions
      *> rules: [GR-8.5.1.4-2]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> ISO §2023:8.5.1.4 GR2 — each UTF-16 surrogate half is one
      *>   character position
      *> Rule: "The high-half 2 octets and the low-half 2 octets of a
      *>   four-octet sequence defined in the UTF-16 format of ISO/IEC
      *>   10646 are each treated as a single character
      *>   position." NOTE: "Each two-octet code element of UTF-16 is
      *>   treated in COBOL as though it were itself a character."
      *> cite.py --check 8.5.1.4 "The high-half 2 octets and the
      *>   low-half 2 octets of a four-octet sequence defined in the
      *>   UTF-16 format of ISO/IEC 10646 are each treated as a single
      *>   character position." -> OK  §2023:8.5.1.4 GR2  (Limitations of
      *>   character handling)
      *> cite.py --check 8.5.1.4 "Each two-octet code element of UTF-16
      *>   is treated in COBOL as though it were itself a character" ->
      *>   OK  §2023:8.5.1.4 GR2  (Limitations of character handling)
      *> cite.py --check 8.5.1.4 "The following processing limitations
      *>   shall apply when ISO/IEC 10646 is chosen as a computer's
      *>   coded character set" -> OK  §2023:8.5.1.4   (Limitations of
      *>   character handling)
      *> The national set is UTF-16 (docs/CONFORMANCE.md DOC-A.1-188).
      *>   U+1F600 is the four-octet sequence D83D DE00: a high half and
      *>   a low half, TWO positions.
      *> Derivation:
      *>   FUNCTION LENGTH of NX"D83DDE00" = 2 (not 1)    -> "LEN=2"
      *>   PIC N(4) VALUE NX"0061D83DDE000062" (a, pair, b):
      *>     position 2 is the high half alone            -> "P2=HIGH"
      *>     position 3 is the low half alone             -> "P3=LOW"
      *>     position 4 is b (the pair is not 1 position) -> "P4=B"
      *>   INSPECT TALLYING FOR CHARACTERS counts 4       -> "CNT=4"
      *>   MOVE the pair to PIC N(1): right truncation keeps the high
      *>     half only, no special handling -> "TRUNC=HIGH"
      *>   FUNCTION REVERSE of the pair = DE00 then D83D  -> "REV=SPLIT"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L1C05M.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N4  PIC N(4) VALUE NX"0061D83DDE000062".
       01 W-N1  PIC N(1).
       01 W-N2  PIC N(2).
       01 W-CNT PIC 9 VALUE 0.
       01 W-LEN PIC 9.
       PROCEDURE DIVISION.
       MAIN.
           MOVE FUNCTION LENGTH(NX"D83DDE00") TO W-LEN.
           DISPLAY "LEN=" W-LEN.
           IF W-N4(2:1) = NX"D83D"
               DISPLAY "P2=HIGH"
           ELSE
               DISPLAY "P2=OTHER"
           END-IF.
           IF W-N4(3:1) = NX"DE00"
               DISPLAY "P3=LOW"
           ELSE
               DISPLAY "P3=OTHER"
           END-IF.
           IF W-N4(4:1) = NX"0062"
               DISPLAY "P4=B"
           ELSE
               DISPLAY "P4=OTHER"
           END-IF.
           INSPECT W-N4 TALLYING W-CNT FOR CHARACTERS.
           DISPLAY "CNT=" W-CNT.
           MOVE NX"D83DDE00" TO W-N1.
           IF W-N1 = NX"D83D"
               DISPLAY "TRUNC=HIGH"
           ELSE
               DISPLAY "TRUNC=OTHER"
           END-IF.
           MOVE FUNCTION REVERSE(NX"D83DDE00") TO W-N2.
           IF W-N2 = NX"DE00D83D"
               DISPLAY "REV=SPLIT"
           ELSE
               DISPLAY "REV=OTHER"
           END-IF.
           GOBACK.
       END PROGRAM L1C05M.
