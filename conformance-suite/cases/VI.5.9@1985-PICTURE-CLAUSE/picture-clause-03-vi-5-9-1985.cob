      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: w85_1985-PICTURE-legal-forms
      *> rules: [1985-SR-VI.5.9.3-4, 1985-SR-VI.5.9.3-5, 1985-GR-VI.5.9.4-6, 1985-GR-VI.5.9.5-3]
      *> accept: [85]
      *>---
      *> Rows 1985-SR-VI.5.9.3-4, 1985-SR-VI.5.9.3-5, 1985-GR-
      *>   VI.5.9.4-6 and 1985-GR-VI.5.9.5-3 (THE PICTURE
      *>   CLAUSE): one program of the legal forms.
      *> SR4 §1985:VI.5.9.3 SR4: "The maximum number of
      *>   characters allowed in the character-string is 30."
      *>   V30 is the 30-character string of 14 pairs 9B and
      *>   then 99 (16 digit positions, 14 insertion B). SR5
      *>   §1985:VI.5.9.3 SR5: "The PICTURE clause must be
      *>   specified for every elementary item except an index
      *>   data item" (and the subject of RENAMES, which the
      *>   rule prohibits it for): IDX is an index data item
      *>   and RN a RENAMES entry, neither with a PICTURE. GR6
      *>   §1985:VI.5.9.4 GR6: a numeric edited item has "The
      *>   number of digit positions that can be represented
      *>   in the PICTURE character-string must range from 1
      *>   to 18 inclusive", and "The character-string must
      *>   contain at least one" editing symbol: E1 is the
      *>   one-position PICTURE Z (one digit position, one
      *>   editing symbol), and V30 has 16 digit positions.
      *>   GR3 §1985:VI.5.9.5 GR3: "Floating insertion editing
      *>   and editing by zero suppression and replacement are
      *>   mutually exclusive in a PICTURE clause." FL uses
      *>   floating insertion alone, ZS zero suppression alone
      *>   and AS replacement alone.
      *> Derivation. A: the 16 digits 1234567890123456 fill
      *>   the 16 digit positions in order, a space (the B)
      *>   following each of the first fourteen: 1 2 3 4 5 6 7
      *>   8 9 0 1 2 3 4 then 56. B: zero in PICTURE Z is a
      *>   leading zero replaced by a space: the line shows a
      *>   space between the brackets. C: 5 shows as 5. D: 5.5
      *>   in $$$9.99 has the integer digits 005, the leading
      *>   zeros of the floating positions are replaced by
      *>   spaces and the currency symbol is placed just left
      *>   of the first nonzero digit: two spaces, $5.50. E:
      *>   ZZ9.99 shows two spaces then 5.50. F: **9.99
      *>   replaces the leading zeros by asterisks: **5.50. G:
      *>   RN names GA THRU GB, the two characters XY.
      *> How it can fail: a compiler that rejects the
      *>   30-character string, the 1-digit string, an index
      *>   data item with no PICTURE or a RENAMES entry, or
      *>   edits wrongly.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PICT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  SRC16  PIC 9(16) VALUE 1234567890123456.
       01  V30    PIC 9B9B9B9B9B9B9B9B9B9B9B9B9B9B99.
       01  E1     PIC Z.
       01  FL     PIC $$$9.99.
       01  ZS     PIC ZZ9.99.
       01  AS     PIC **9.99.
       01  GRP.
           05  GA PIC X VALUE "X".
           05  GB PIC X VALUE "Y".
       66  RN RENAMES GA THRU GB.
       77  IDX    USAGE INDEX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE SRC16 TO V30.
           DISPLAY "A " V30.
           MOVE 0 TO E1.
           DISPLAY "B <" E1 ">".
           MOVE 5 TO E1.
           DISPLAY "C <" E1 ">".
           MOVE 5.5 TO FL.
           DISPLAY "D " FL.
           MOVE 5.5 TO ZS.
           DISPLAY "E " ZS.
           MOVE 5.5 TO AS.
           DISPLAY "F " AS.
           DISPLAY "G " RN.
           EXIT PROGRAM.
       END PROGRAM W85PICT.
      *>--- test
      *> id: 1985-SR-VI_5_9_3-5
      *> rules: [1985-SR-VI.5.9.3-5]
      *> portable: unverified
      *>---
      *> §1985:VI.5.9.3 SR5 (THE PICTURE CLAUSE). A refusal: the rule
      *> forbids line 6 of the program below, and WiseOwl refuses it at
      *> 85 with COBOL0881 there; a compiler that accepts it fails.
      *> Placed from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PICTST.
000300 ENVIRONMENT DIVISION.
000400 DATA DIVISION.
000500 WORKING-STORAGE SECTION.
000600 01  WS-A.
000700 PROCEDURE DIVISION.
000800 P1.
000900     MOVE "A" TO WS-A.
001000     DISPLAY WS-A.
001100     STOP RUN.
      *>--- test
      *> id: g85_bf11_04
      *> rules: [1985-SR-VI.5.9.3-6]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.3 SR6 - "PIC is an abbreviation for PICTURE." The
      *> abbreviation is the same clause, so PIC and PICTURE (each with
      *> and without IS) describe identical items. WA and WB are X(4):
      *> "ABCDEFG" moved in is truncated on the right to 4 characters
      *> [ABCD] (VI.6.19.4 GR4a). WC and WD are ZZ9.99: 12.34 aligns as
      *> 012.34 and the leading zero is suppressed to a space, [ 12.34]
      *> (VI.5.9.5 GR1a). An abbreviation refused,
      *> or bound to a different character-string, changes one side of
      *> a pair.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. G85BF1104.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01  WA    PIC X(4).
000600 01  WB    PICTURE X(4).
000700 01  WC    PIC IS ZZ9.99.
000800 01  WD    PICTURE IS ZZ9.99.
000900 PROCEDURE DIVISION.
001000 MAIN-PARA.
001100     MOVE "ABCDEFG" TO WA.
001200     MOVE "ABCDEFG" TO WB.
001300     MOVE 12.34 TO WC.
001400     MOVE 12.34 TO WD.
001500     DISPLAY "A=[" WA "]".
001600     DISPLAY "B=[" WB "]".
001700     DISPLAY "C=[" WC "]".
001800     DISPLAY "D=[" WD "]".
001900     EXIT PROGRAM.
       END PROGRAM G85BF1104.
      *>--- test
      *> id: 1985-SR-VI_5_9_3-7
      *> rules: [1985-SR-VI.5.9.3-7]
      *> accept: [85]
      *>---
      *> §1985:VI.5.9.3 SR7: "The asterisk when used as the zero
      *> suppression symbol and the clause BLANK WHEN ZERO may not
      *> appear in the same entry." The legal forms: an asterisk
      *> picture with no BLANK WHEN ZERO clause, and BLANK WHEN ZERO
      *> on a picture that suppresses with Z. A holds 5 under
      *> ***9, which puts an asterisk in each leading-zero position
      *> (§1985:VI.5.9.4 GR8d: "Each '*' (asterisk) in the
      *> character-string represents a leading numeric character
      *> position into which an asterisk will be placed when the
      *> content of that position is a leading zero"). B holds zero
      *> under BLANK WHEN ZERO, so it holds nothing but spaces
      *> (§1985:VI.5.4.4 GR1: "the item will contain nothing but
      *> spaces if the value of the item is zero"). A leg fails if a
      *> compiler refuses either entry.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB3178SR5937.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A           PIC ***9.
       01  B           PIC Z9 BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE 5 TO A.
           MOVE 0 TO B.
           DISPLAY "[" A "]".
           DISPLAY "[" B "]".
           EXIT PROGRAM.
       END PROGRAM PB3178SR5937.
      *>--- test
      *> id: pb5924-pic-content-symbols-85
      *> rules: [1985-SR-VI.5.9.6-p2]
      *> accept: [85]
      *>---
      *> kb/Work PB5924. §1985:VI.5.9.6 (cite.py: OK): "at least two
      *> occurrences of one of the symbols '+', '-', or 'cs' must be
      *> present"
      *> Each admitted shape: two of '+', '-' or cs alone (floating
      *> insertion), or one of A X Z 9 '*'. Compiles, and each edits as
      *> the floating-insertion and suppression rules give.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59240.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E1 PIC ++.
       01  E2 PIC --.
       01  E3 PIC $$.
       01  E4 PIC **.
       01  E5 PIC Z.
       01  E6 PIC 9.
       01  E7 PIC A.
       01  E8 PIC X.
       01  E6-E PIC X.
       PROCEDURE DIVISION.
       P0.
           MOVE -5 TO E1.
           MOVE -3 TO E2.
           MOVE 7 TO E3.
           MOVE 4 TO E4.
           MOVE 6 TO E5.
           MOVE 8 TO E6.
           MOVE "Q" TO E7.
           MOVE "R" TO E8.
           MOVE E6 TO E6-E
           DISPLAY "[" E1 "][" E2 "][" E3 "][" E4 "][" E5 "][" E6-E
               "][" E7 "][" E8 "]".
           MOVE 5 TO E1.
           MOVE 3 TO E2.
           DISPLAY "[" E1 "][" E2 "]".
           EXIT PROGRAM.
       END PROGRAM PB59240.
      *>--- test
      *> id: pb5924-pic-single-cs-85
      *> rules: [1985-SR-VI.5.9.6-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.5.9.6 (cite.py: OK): "at least two
      *> occurrences of one of the symbols '+', '-', or 'cs' must be
      *> present"
      *> PIC $B holds none of A X Z 9 * and only one currency symbol:
      *> refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59249.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC $B.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "X".
           STOP RUN.
      *>--- test
      *> id: pb5924-pic-single-plus-85
      *> rules: [1985-SR-VI.5.9.6-p2]
      *> portable: unverified
      *>---
      *> kb/Work PB5924. §1985:VI.5.9.6 (cite.py: OK): "at least two
      *> occurrences of one of the symbols '+', '-', or 'cs' must be
      *> present"
      *> PIC + holds none of A X Z 9 * and only one '+': refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59248.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  E PIC +.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "X".
           STOP RUN.
