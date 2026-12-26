      *>--- conformance-case
      *> id: r85-picture-without-a-digit-position
      *> rules: [1985-GR-VI.5.9.4-3, 1985-SR-VI.5.9.6-p2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-counts-and-places-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR3a: "The number of digit positions that can be
      *> described by the PICTURE character-string must range from 1 to
      *> 18 inclusive".
      *> SV describes no digit position.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85PCP1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W-A PIC SV.
       01  W-B PIC 9(16)PP.
       01  W-C PIC Z(16)PP.
       01  W-D PIC 999DB.
       01  W-E PIC 99-.
       01  W-F PIC ZZ.99.
       01  W-G PIC --999.
       PROCEDURE DIVISION.
       P1.
           DISPLAY "OK".
           STOP RUN.
