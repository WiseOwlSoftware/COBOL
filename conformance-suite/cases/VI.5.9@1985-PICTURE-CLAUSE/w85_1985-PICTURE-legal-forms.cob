      *>--- conformance-case
      *> id: w85_1985-PICTURE-legal-forms
      *> rules: [1985-SR-VI.5.9.3-4, 1985-SR-VI.5.9.3-5,
      *>    1985-GR-VI.5.9.4-6, 1985-GR-VI.5.9.5-3]
      *> accept: [85]
      *> source-format: fixed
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
           STOP RUN.
