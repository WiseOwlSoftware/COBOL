      *>--- conformance-case
      *> id: pb845_national_bit_user_words
      *> rules: []
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB6904 (review R1-4): the native character set is
      *> "The implementor-defined character set" (§1985:III.2 p179),
      *> and a CLASS THRU phrase names "the contiguous characters in
      *> the native character set" between its two literals
      *> (§1985:VI.4.5.4 GR10), so only those two end characters are
      *> in the class for certain and no character is outside it for
      *> certain. The class tests here read only end characters.
      *> kb/Work PB845. COBOL-85's 8.9 list does not reserve NATIONAL or
      *> BIT (both were added in COBOL-2002), so at this edition each is
      *> an ordinary user-defined word, in every slot that names
      *> something. Since PB845 the two words are reservation-gated (a
      *> NAME only where 8.9 leaves them free), and these two programs
      *> are the witness that the gate frees them at 85 in each slot: a
      *> data-name and an index-name in the first, a class-name and a
      *> data-name in the second (8.3.2.2 lets a word name only one
      *> type of thing per source element, hence two programs; a
      *> mnemonic-name would name an implementor-name, which is the
      *> implementor's, §1985:C.2 item 12). The
      *> 2002 negatives hold the other side, ISO 8.3.2.1 1): "Reserved
      *> words shall not be used as user-defined words".
      *> EXPECTED, by the rule: A / B2 / I2 / CLASS TRUE / M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB845B.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 BIT PIC X VALUE "A".
       01 T.
          05 E PIC X(2) OCCURS 3 INDEXED BY NATIONAL.
       PROCEDURE DIVISION.
       PB4305-LEAD.
           DISPLAY BIT
           MOVE "B2" TO E (2)
           SET NATIONAL TO 2
           DISPLAY E (NATIONAL)
           SET NATIONAL UP BY 1
           MOVE "I2" TO E (NATIONAL)
           DISPLAY E (3)
           CALL "PB845C"
           STOP RUN.
       END PROGRAM PB845B.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB845C.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS BIT IS "A" THRU "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 Y PIC X VALUE "C".
       01 NATIONAL PIC X VALUE "M".
       PROCEDURE DIVISION.
       PB4305-LEAD.
           IF Y BIT
               DISPLAY "CLASS TRUE"
           ELSE
               DISPLAY "CLASS FALSE"
           END-IF
           DISPLAY NATIONAL
           EXIT PROGRAM.
       END PROGRAM PB845C.
