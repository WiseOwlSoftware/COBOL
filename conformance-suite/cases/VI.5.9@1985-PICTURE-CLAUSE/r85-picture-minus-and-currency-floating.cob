      *>--- conformance-case
      *> id: r85-picture-minus-and-currency-floating
      *> rules: [1985-GR-VI.5.9.5-9]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-counts-and-places-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR9: "The symbols '+', '-', '*', 'Z', and the
      *> currency symbol, when used as floating replacement characters,
      *> are mutually exclusive within a given character-string."
      *> The string has two floating strings, of the minus sign and of
      *> the currency symbol.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PCP7.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC S9V9.
       01  W-B PIC 9(16)PP.
       01  W-C PIC Z(16)PP.
       01  W-D PIC 999DB.
       01  W-E PIC 99-.
       01  W-F PIC ZZ.99.
<<     01  W-G PIC --$$9.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
