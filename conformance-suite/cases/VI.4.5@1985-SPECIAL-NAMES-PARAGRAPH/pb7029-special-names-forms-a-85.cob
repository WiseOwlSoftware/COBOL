      *>--- conformance-case
      *> id: pb7029-special-names-forms-a-85
      *> rules: [1985-FMT-VI.4.5.2]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.2 (THE SPECIAL-NAMES PARAGRAPH), the first part of the general format: an
      *> implementor-name with an IS mnemonic-name and the ON STATUS and OFF STATUS phrases in either
      *> order, STATUS and IS optional in each, and an entry that names only ON STATUS; an ALPHABET
      *> clause naming STANDARD-2, a CLASS clause of single literals and DECIMAL-POINT IS COMMA.
      *> §1985:VI.4.5.4 GR2 and GR3: a condition-name reads the status of the switch, and SET alters it
      *> through the mnemonic-name. SWITCH-2 and SWITCH-3 have no mnemonic-name, so their status is
      *> the external facility's and is only declared.
      *> Expected: after SET M1 TO ON the ON condition-name C11 is true and the OFF one C12 false ("M1
      *> ON"); after SET M1 TO OFF the reverse ("M1 OFF"); M4 with C41 (ON) and C42 (OFF) likewise; "B"
      *> and "C" are in the class CL1 of the literals "A" "B" "C" ("B,C IN CL1").
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SNFORMA.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 M1 ON STATUS IS C11 OFF C12
           SWITCH-2 ON C21
           SWITCH-3 ON C31 OFF STATUS IS C32
           SWITCH-4 M4 ON STATUS IS C41 OFF IS C42
           ALPHABET AL1 IS STANDARD-2
           CLASS CL1 "A" "B" "C"
           DECIMAL-POINT IS COMMA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  CHR PIC XX VALUE "BC".
       PROCEDURE DIVISION.
       P1.
           SET M1 TO ON.
           IF C11 AND NOT C12 DISPLAY "M1 ON".
           SET M1 TO OFF.
           IF C12 AND NOT C11 DISPLAY "M1 OFF".
           SET M4 TO ON.
           IF C41 AND NOT C42 DISPLAY "M4 ON".
           SET M4 TO OFF.
           IF C42 AND NOT C41 DISPLAY "M4 OFF".
           IF CHR IS CL1 DISPLAY "B,C IN CL1".
           STOP RUN.
