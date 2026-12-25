      *>--- conformance-case
      *> id: r85-picture-edited-19-positions-with-p
      *> rules: [1985-GR-VI.5.9.4-8, 1985-GR-VI.5.9.4-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-counts-and-places-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR8, symbol P: "Scaling position characters are
      *> counted in determining the maximum number of digit positions
      *> (18) in numeric edited items or numeric items."
      *> Z(17)PP of a numeric edited item has 17 symbols Z and two
      *> symbols P: 19 positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PCP3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC S9V9.
       01  W-B PIC 9(16)PP.
<<     01  W-C PIC Z(17)PP.
       01  W-D PIC 999DB.
       01  W-E PIC 99-.
       01  W-F PIC ZZ.99.
       01  W-G PIC --999.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
