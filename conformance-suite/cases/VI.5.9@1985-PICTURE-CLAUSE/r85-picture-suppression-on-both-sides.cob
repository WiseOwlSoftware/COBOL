      *>--- conformance-case
      *> id: r85-picture-suppression-on-both-sides
      *> rules: [1985-GR-VI.5.9.5-8]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-counts-and-places-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR8: "there are only two ways of representing
      *> zero suppression. One way is to represent any or all of the
      *> leading numeric character positions to the left of the decimal
      *> point by suppression symbols. The other way is to represent all
      *> of the numeric character positions in the PICTURE
      *> character-string by suppression symbols."
      *> ZZ.Z9 suppresses a position to the right of the point and not
      *> all positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PCP6.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-A PIC S9V9.
       01  W-B PIC 9(16)PP.
       01  W-C PIC Z(16)PP.
       01  W-D PIC 999DB.
       01  W-E PIC 99-.
<<     01  W-F PIC ZZ.Z9.
       01  W-G PIC --999.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
