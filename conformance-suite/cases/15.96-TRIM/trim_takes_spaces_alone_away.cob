      *>--- conformance-case
      *> id: trim_takes_spaces_alone_away
      *> rules: [2014-RV-15.89.3-1, 2014-RV-15.89.3-2,
      *>    2014-RV-15.89.3-3, RV-15.96.4-1, RV-15.96.4-2, RV-15.96.4-3]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2014:15.89.3 RV1 to RV3: TRIM returns the characters from or
      *> up to the outermost position "that does not contain a space
      *> character" (§2023:15.96.4 RV1 to RV3, with the space as the
      *> default of argument-2). X holds two spaces, X"09", A, X"A0" and
      *> two spaces. In ASCII X"09" is the horizontal tabulation, in
      *> Latin-1 X"A0" the no-break space: neither is the character
      *> space, so both stay. LEADING and TRAILING leave five
      *> characters, no phrase leaves three. Fails if every character of
      *> white space is removed.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TRMSPAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  FILLER PIC X(2) VALUE SPACES.
           05  M.
               10  FILLER PIC X VALUE X"09".
               10  FILLER PIC X VALUE "A".
               10  FILLER PIC X VALUE X"A0".
           05  FILLER PIC X(2) VALUE SPACES.
       01  X REDEFINES G PIC X(7).
       01  R PIC X(7).
       01  L PIC 9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE FUNCTION LENGTH (FUNCTION TRIM (X LEADING)) TO L
           IF L = 5 DISPLAY "LEADING 5"
           ELSE DISPLAY "LEADING WRONG" END-IF
           MOVE FUNCTION LENGTH (FUNCTION TRIM (X TRAILING)) TO L
           IF L = 5 DISPLAY "TRAILING 5"
           ELSE DISPLAY "TRAILING WRONG" END-IF
           MOVE FUNCTION LENGTH (FUNCTION TRIM (X)) TO L
           IF L = 3 DISPLAY "BOTH 3"
           ELSE DISPLAY "BOTH WRONG" END-IF
           MOVE FUNCTION TRIM (X) TO R
           IF R (1:3) = M DISPLAY "THE THREE CHARACTERS"
           ELSE DISPLAY "OTHER CHARACTERS" END-IF
           STOP RUN.
