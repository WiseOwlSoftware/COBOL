      *>--- conformance-case
      *> id: pb7029-special-names-forms-b-85
      *> rules: [1985-FMT-VI.4.5.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.2 (THE SPECIAL-NAMES PARAGRAPH): switch entries written OFF-first with the optional
      *> STATUS and IS words left out, an entry with a mnemonic-name and IS before it, an entry with
      *> OFF STATUS alone and no mnemonic-name; a SYMBOLIC CHARACTERS clause with IS and CURRENCY SIGN.
      *> §1985:VI.4.5.4 GR2 and GR3 as in form A. §1985:VI.4.5.3 SR8 and SR9: SYM1 and SYM2 are
      *> paired with ordinals 5 and 6, so they are two different characters.
      *> Expected: SET M1 TO OFF makes C11 true and C12 false ("M1 OFF"), SET M1 TO ON the reverse
      *> ("M1 ON"); M2 with C21 (OFF) and C22 (ON), M3 with C32 (OFF) and C31 (ON); SYM1 and SYM2 differ
      *> ("SYMBOLS DIFFER"); with CURRENCY SIGN IS "#" the edited item PIC #9 holds 7 as "#7".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNFORMB.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 M1 OFF STATUS IS C11 ON C12
           SWITCH-2 M2 OFF STATUS C21 ON STATUS IS C22
           SWITCH-3 IS M3 ON STATUS IS C31 OFF STATUS IS C32
           SWITCH-4 OFF STATUS IS C41
           SYMBOLIC SYM1 SYM2 IS 5 6
           CURRENCY "#".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X.
       01  W2 PIC X.
       01  ED PIC #9.
       PROCEDURE DIVISION.
       P1.
           SET M1 TO OFF.
           IF C11 AND NOT C12 DISPLAY "M1 OFF".
           SET M1 TO ON.
           IF C12 AND NOT C11 DISPLAY "M1 ON".
           SET M2 TO OFF.
           IF C21 AND NOT C22 DISPLAY "M2 OFF".
           SET M2 TO ON.
           IF C22 AND NOT C21 DISPLAY "M2 ON".
           SET M3 TO ON.
           IF C31 AND NOT C32 DISPLAY "M3 ON".
           SET M3 TO OFF.
           IF C32 AND NOT C31 DISPLAY "M3 OFF".
           MOVE SYM1 TO W1.
           MOVE SYM2 TO W2.
           IF W1 NOT = W2 DISPLAY "SYMBOLS DIFFER".
           MOVE 7 TO ED.
           DISPLAY ED.
           STOP RUN.
