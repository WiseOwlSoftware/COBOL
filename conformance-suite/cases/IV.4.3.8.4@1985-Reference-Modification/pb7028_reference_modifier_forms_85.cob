      *>--- conformance-case
      *> id: pb7028_reference_modifier_forms_85
      *> rules: [1985-FMT-IV.4.3.8.4.2, 1985-SR-IV.4.3.8.4.3-1,
      *>    1985-SR-IV.4.3.8.4.3-2, 1985-SR-IV.4.3.8.4.3-5,
      *>    1985-SR-IV.4.3.8.3.3-2, 1985-GR-IV.4.3.8.4.4-1,
      *>    1985-GR-IV.4.3.8.4.4-4]
      *> accept: [85]
      *> requires: [intrinsic-function-module]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: reference modification in each form of its
      *> general format (§1985:IV.4.3.8.4.2): data-name-1 or FUNCTION
      *> function-name-1 with or without an argument list, followed by
      *> (leftmost-character-position:[length]) with the length given
      *> or omitted. §1985:IV.4.3.8.4.3 SR1 (cite.py: OK):
      *> "Data-name-1 must reference a data item whose usage is
      *> DISPLAY." SR2 (cite.py: OK): "Leftmost-character-position and
      *> length must be arithmetic expressions." SR5 (cite.py: OK):
      *> "The function referenced by function-name-1 and its
      *> arguments, if any, must be an alphanumeric function."
      *> §1985:IV.4.3.8.3.3 SR2 (cite.py: OK): "A reference-modifier
      *> may be specified only for functions of the category
      *> alphanumeric."
      *> General rules (§1985:IV.4.3.8.4.4 GR4 item b, cite.py: OK):
      *> "If length is not specified, the unique data item extends
      *> from and includes the character identified by
      *> leftmost-character-position up to and including the rightmost
      *> character of the data item"; (GR2, cite.py: OK) a numeric
      *> item is operated upon "as if it were redefined as an
      *> alphanumeric data item of the same size".
      *> Derivation, with NAME-X = ABCDEFGH, NUMV = 1234 (usage
      *> DISPLAY, unsigned), I = 2, N = 3: A: positions 3 and 4 are
      *> CD. B: the position I + 1 = 3 and the length N * 2 = 6
      *> (arithmetic expressions) give CDEFGH. C: from position 7 to
      *> the rightmost character, GH. D: the numeric item is read as
      *> the characters 1234, positions 2 and 3 are 23. E: the
      *> alphanumeric function UPPER-CASE ("abcdef") is ABCDEF,
      *> positions 2 to 4 BCD. F: MAX of two equal arguments AB is AB,
      *> its second character B. G: the function CURRENT-DATE takes no
      *> argument; its first four characters are a year of digits, so
      *> the class test NUMERIC holds. H: the reference-modified
      *> receiver NAME-X (1:2) is replaced by ZZ and the whole item is
      *> ZZCDEFGH.
      *> How it can fail: a compiler that counts positions from 0,
      *> takes the length as an end position, rejects an expression in
      *> a reference modifier, refuses the function forms or ignores
      *> the omitted length.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028RMF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NAME-X PIC X(8) VALUE "ABCDEFGH".
       01  NUMV PIC 9(4) VALUE 1234.
       01  I PIC 9 VALUE 2.
       01  N PIC 9 VALUE 3.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "A " NAME-X (3:2).
           DISPLAY "B " NAME-X (I + 1 : N * 2).
           DISPLAY "C " NAME-X (7:).
           DISPLAY "D " NUMV (2:2).
           DISPLAY "E " FUNCTION UPPER-CASE ("abcdef") (2:3).
           DISPLAY "F " FUNCTION MAX ("AB" "AB") (2:1).
           IF FUNCTION CURRENT-DATE (1:4) IS NUMERIC
               DISPLAY "G NUMERIC".
           MOVE "ZZ" TO NAME-X (1:2).
           DISPLAY "H " NAME-X.
           STOP RUN.
