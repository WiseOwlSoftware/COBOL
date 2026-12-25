      *>--- conformance-case
      *> id: 1985-GR-VI_5_9_4-6
      *> rules: [1985-GR-VI.5.9.4-6]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: 1985-GR-VI_5_9_4-6-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR6a: "The number of digit positions that can
      *> be represented in the PICTURE character-string must range from
      *> 1 to 18 inclusive".
      *> The numeric edited item has 19 digit positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICNE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC Z(18)9.
       PROCEDURE DIVISION.
       P1.
           MOVE 5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
