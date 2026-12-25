      *>--- conformance-case
      *> id: r85-picture-numeric-19-digits
      *> rules: [1985-GR-VI.5.9.4-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-numeric-19-digits-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR3a: "The number of digit positions that can
      *> be described by the PICTURE character-string must range from 1
      *> to 18 inclusive".
      *> The numeric item has 19 digit positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85D19.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  N PIC 9(19).
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO N.
           IF N = 5 DISPLAY "FIVE" ELSE DISPLAY "NOT FIVE".
           STOP RUN.
