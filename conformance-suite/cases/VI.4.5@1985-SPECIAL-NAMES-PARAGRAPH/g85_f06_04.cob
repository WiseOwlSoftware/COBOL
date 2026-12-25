      *>--- conformance-case
      *> id: g85_f06_04
      *> rules: [1985-GR-VI.4.5.4-1]
      *> accept: [85, 2002]
      *> source-format: fixed
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> §1985:VI.4.5.4 GR1 - every clause of the container's
      *>   SPECIAL-NAMES paragraph applies to the contained program
      *>   G85F0604I (which has no SPECIAL-NAMES of its own). No
      *>   switch entry is among them: an external switch is "defined
      *>   and named by the implementor" (§1985:C.2 item 5).
      *> Lines and the clause each pins (each fails if the contained
      *> program sees the default instead of the container's clause):
      *>   DP=    DECIMAL-POINT IS COMMA (the literal 12,5 and the
      *>          edited picture Z9,99)
      *>   CUR=   CURRENCY SIGN IS "#" with DECIMAL-POINT IS COMMA
      *>   CLASS= CLASS HEXDIG
      *>   SYM=   SYMBOLIC CHARACTERS STAR IS 1 IN PUNCT (the first
      *>          character of the alphabet PUNCT, "*")
      *>   SEP=   the program G85F0604S behind END PROGRAM is not
      *>          contained in the first one: the comma, the period
      *>          and the currency sign $ have their own meaning there.
      *>          Fails if a clause stays in force for the rest of the
      *>          source.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0604.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       SPECIAL-NAMES.
           ALPHABET PUNCT IS "*" "-"
           SYMBOLIC CHARACTERS STAR IS 1 IN PUNCT
           CLASS HEXDIG IS "0" THRU "9" "A" THRU "F"
           CURRENCY SIGN IS "#"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-DUMMY PIC X.
       PROCEDURE DIVISION.
       P-MAIN.
           CALL "G85F0604I".
           CALL "G85F0604S".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0604I.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-E   PIC Z9,99.
       01  WS-ED  PIC ##.##9,99.
       01  WS-X   PIC X(4) VALUE "0A9F".
       01  WS-S   PIC X(3).
       PROCEDURE DIVISION.
       P-INNER.
           MOVE 12,5 TO WS-E.
           DISPLAY "DP=" WS-E.
           MOVE 1234,5 TO WS-ED.
           DISPLAY "CUR=" WS-ED.
           IF WS-X IS HEXDIG
               DISPLAY "CLASS 0A9F=YES"
           ELSE
               DISPLAY "CLASS 0A9F=NO".
           MOVE ALL STAR TO WS-S.
           DISPLAY "SYM=" WS-S.
           EXIT PROGRAM.
       END PROGRAM G85F0604I.
       END PROGRAM G85F0604.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G85F0604S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-SE  PIC $$,$$9.99.
       PROCEDURE DIVISION.
       P-SEP.
           MOVE 1234.5 TO WS-SE.
           DISPLAY "SEP=" WS-SE.
           EXIT PROGRAM.
       END PROGRAM G85F0604S.
