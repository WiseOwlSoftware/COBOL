      *>--- conformance-case
      *> id: pb5175-trailing-currency-85
      *> rules: [SR-13.18.40.3-26, 1985-GR-VI.5.9.5-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: pb5175-trailing-currency-85-control
      *>---
      *> kb/Work PB5175 - §1985:VI.5.9.5 GR6: "The currency symbol must
      *> be the leftmost character position to be counted in the size of
      *> the item except that it can be preceded by either a '+' or a
      *> '-' symbol." The chart of §1985:VI.5.9.6 has the same one place
      *> for a currency symbol that does not float. COBOL-2002 adds the
      *> trailing place, "the rightmost symbol in character-string-1"
      *> (§2002:13.16.38.2 SR23, §2023:13.18.40.3 SR26).
      *> PIC 999$ puts the currency symbol last. Fails if the rule of
      *> 2002 is used at 85 too.
      *> pb5175-trailing-currency is the accepted side from COBOL-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5175TC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  E1 PIC 999$.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK".
           STOP RUN.
