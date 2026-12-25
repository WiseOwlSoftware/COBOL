      *>--- conformance-case
      *> id: r85-picture-db-not-rightmost
      *> rules: [1985-GR-VI.5.9.5-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-counts-and-places-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR6: "When the symbols 'CR' or 'DB' are used
      *> they represent two character positions in determining the size
      *> of the item and they must represent the rightmost character
      *> positions that are counted in the size of the item."
      *> A digit position follows DB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PCP4.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC S9V9.
       01  W-B PIC 9(16)PP.
       01  W-C PIC Z(16)PP.
<<     01  W-D PIC 99DB9.
       01  W-E PIC 99-.
       01  W-F PIC ZZ.99.
       01  W-G PIC --999.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
