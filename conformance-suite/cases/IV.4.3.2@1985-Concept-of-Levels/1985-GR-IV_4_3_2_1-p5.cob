      *>--- conformance-case
      *> id: 1985-GR-IV_4_3_2_1-p5
      *> rules: [1985-GR-IV.4.3.2.1-p5]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85], why: "the source text shows
      *>    the level-number of the entry that is subdivided"}
      *> control: 1985-GR-IV_4_3_2_1-p5-control
      *>---
      *> §1985:IV.4.3.2.1 p5: level-number 77 is that of "noncontiguous
      *> data items, which are not subdivisions of other items, and are
      *> not themselves subdivided". On the marked line an entry of
      *> level 05 subdivides one of level 77.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. L77SUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     77  W77. 05 W77-A PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY W77.
           STOP RUN.
