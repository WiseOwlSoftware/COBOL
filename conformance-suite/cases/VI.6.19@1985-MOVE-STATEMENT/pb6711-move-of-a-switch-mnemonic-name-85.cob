      *>--- conformance-case
      *> id: pb6711-move-of-a-switch-mnemonic-name-85
      *> rules: [1985-SR-VI.6.19.3-1]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB6711 - §1985:VI.6.19.3 SR1: "Literal-1 or the data item referenced by identifier-1
      *> represents the sending area". SW1 is a mnemonic-name SPECIAL-NAMES declares for a switch, never
      *> a data item, so MOVE SW1 TO V is refused, and the refusal says what SW1 is (COBOL1639), not
      *> that no declaration gives the name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6711MS.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SWITCH-1 IS SW1 ON STATUS IS S1-ON.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 V PIC X.
       PROCEDURE DIVISION.
       P0.
           MOVE SW1 TO V.
           STOP RUN.
