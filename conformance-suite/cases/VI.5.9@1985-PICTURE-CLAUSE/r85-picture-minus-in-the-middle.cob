      *>--- conformance-case
      *> id: r85-picture-minus-in-the-middle
      *> rules: [1985-GR-VI.5.9.5-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-counts-and-places-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR6: "The symbol '+' or '-', when used, must be
      *> either the leftmost or rightmost character position to be
      *> counted in the size of the item."
      *> The minus sign of 9-9 is neither.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PCP5.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC S9V9.
       01  W-B PIC 9(16)PP.
       01  W-C PIC Z(16)PP.
       01  W-D PIC 999DB.
<<     01  W-E PIC 9-9.
       01  W-F PIC ZZ.99.
       01  W-G PIC --999.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
