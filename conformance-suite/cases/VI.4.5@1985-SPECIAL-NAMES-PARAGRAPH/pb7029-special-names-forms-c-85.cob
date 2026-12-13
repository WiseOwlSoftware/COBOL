      *>--- conformance-case
      *> id: pb7029-special-names-forms-c-85
      *> rules: [1985-FMT-VI.4.5.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.2 (THE SPECIAL-NAMES PARAGRAPH): a switch entry with IS before the mnemonic-name and
      *> IS before the condition-name, an ALPHABET clause naming STANDARD-1 without IS, a SYMBOLIC
      *> CHARACTERS clause written twice (one name with ARE and one integer; two names with ARE and two
      *> integers), and a CLASS clause with THROUGH. §1985:VI.4.5.3 SR8: the symbolic characters are paired
      *> with their integers by position, so SYM1 and SYM2, both ordinal 5, are one character and SYM3,
      *> ordinal 6, another.
      *> Expected: after SET M1 TO ON the condition-name C11 is true ("M1 ON"); SYM1 equals SYM2
      *> ("SYM1 = SYM2") and SYM3 differs from SYM2 ("SYM3 <> SYM2"); "A" lies in the class CL1 of "A"
      *> THROUGH "C" ("A IN CL1").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNFORMC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS M1 ON IS C11
           ALPHABET AL1 STANDARD-1
           SYMBOLIC CHARACTERS SYM1 ARE 5 SYM2 SYM3 ARE 5 6
           CLASS CL1 "A" THROUGH "C".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1 PIC X.
       01  W2 PIC X.
       01  W3 PIC X.
       01  CHR PIC X VALUE "A".
       PROCEDURE DIVISION.
       P1.
           SET M1 TO ON.
           IF C11 DISPLAY "M1 ON".
           MOVE SYM1 TO W1.
           MOVE SYM2 TO W2.
           MOVE SYM3 TO W3.
           IF W1 = W2 DISPLAY "SYM1 = SYM2".
           IF W3 NOT = W2 DISPLAY "SYM3 <> SYM2".
           IF CHR IS CL1 DISPLAY "A IN CL1".
           STOP RUN.
