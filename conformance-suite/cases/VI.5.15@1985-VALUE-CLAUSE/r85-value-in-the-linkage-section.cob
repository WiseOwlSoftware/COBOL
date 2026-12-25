      *>--- conformance-case
      *> id: r85-value-in-the-linkage-section
      *> rules: [1985-GR-VI.5.15.6-1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: r85-value-in-the-linkage-section-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.6 GR1b: "In level 1, the VALUE clause cannot be
      *> used in the Linkage Section. In the Linkage Section, the VALUE
      *> clause may be used only in condition-name entries."
      *> An item of the Linkage Section has a VALUE clause.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VLNK.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "ABCD".
       PROCEDURE DIVISION.
       P1.
           CALL "P85VLNS" USING W.
           STOP RUN.
       END PROGRAM P85VLNK.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85VLNS.
       DATA DIVISION.
       LINKAGE SECTION.
<<     01  L PIC X(4) VALUE "WXYZ".
       PROCEDURE DIVISION USING L.
       P1.
           DISPLAY "GOT " L.
           EXIT PROGRAM.
       END PROGRAM P85VLNS.
