      *>--- conformance-case
      *> id: fixed_form_literals_keep_their_characters
      *> rules: [GR-6.1-2, 2014-GR-6.1-2, 2002-GR-6-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:6.1 GR2 b) (§2014:6.1, §2002:6): after the logical
      *> conversion of fixed-form lines "all characters of the
      *> computer's coded character set shall be retained in
      *> alphanumeric and national literals".
      *> Lines 1 and 2: the alphanumeric literals keep their small
      *> letters, their several spaces and each special character. A
      *> conversion that folds the line to capitals shows ABZ; one that
      *> takes separators for the space they stand for loses a comma, a
      *> semicolon or a space.
      *> Line 3: a national literal with small letters is not equal to
      *> the one with their capitals. A conversion that spares only what
      *> stands behind a bare quotation symbol makes the two equal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. FXLITCH.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N PIC N(9) VALUE N"aBz,  ;xY".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "aBz +-*/=$,;.()><&:_".
           DISPLAY "[a,  b;  C]".
           IF W-N = N"ABZ,  ;XY" DISPLAY "NATIONAL FOLDED"
           ELSE DISPLAY "NATIONAL KEPT" END-IF.
           STOP RUN.
