      *>--- conformance-case
      *> id: pb7029-special-names-forms-b-85
      *> rules: [1985-FMT-VI.4.5.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.2 (THE SPECIAL-NAMES PARAGRAPH): a SYMBOLIC CHARACTERS clause with IS and
      *> CURRENCY SIGN. The implementor-name entries of the format are not written: an
      *> implementor-name is the implementor's (§1985:C.2 item 12). §1985:VI.4.5.3 SR8 and SR9: SYM1
      *> and SYM2 are paired with ordinals 5 and 6, so they are two different characters.
      *> Expected: SYM1 and SYM2 differ ("SYMBOLS DIFFER"); with CURRENCY SIGN IS "#" the edited item
      *> PIC #9 holds 7 as "#7"; DECIMAL-POINT COMMA leaves IS out, the comma of 2,5 and of PIC 9,9 is
      *> the decimal point, and the item holds "2,5".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNFORMB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SYMBOLIC SYM1 SYM2 IS 5 6
           CURRENCY "#"
           DECIMAL-POINT COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X.
       01  W2 PIC X.
       01  ED PIC #9.
       01  EC PIC 9,9.
       PROCEDURE DIVISION.
       P1.
           MOVE SYM1 TO W1.
           MOVE SYM2 TO W2.
           IF W1 NOT = W2 DISPLAY "SYMBOLS DIFFER".
           MOVE 7 TO ED.
           DISPLAY ED.
           MOVE 2,5 TO EC.
           DISPLAY EC.
           STOP RUN.
