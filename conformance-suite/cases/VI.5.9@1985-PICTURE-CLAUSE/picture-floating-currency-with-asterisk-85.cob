      *>--- conformance-case
      *> id: picture-floating-currency-with-asterisk-85
      *> rules: [1985-GR-VI.5.9.5-3, 1985-GR-VI.5.9.5-9]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: picture-floating-currency-with-asterisk-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR3: "Floating insertion editing and editing by
      *> zero suppression and replacement are mutually exclusive in a
      *> PICTURE clause." The string has a floating string of two
      *> currency symbols and a string of two asterisks.
      *> Fails if the compiler keeps only Z apart from the floating
      *> symbols.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006FA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC $$**9.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
