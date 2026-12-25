      *>--- conformance-case
      *> id: pb5924-l77-subdivided-85
      *> rules: [1985-SR-VI.5.2.2-p1, 1985-GR-VI.5.2.1-p1]
      *> flag: {kind: syntax, at: [85],
      *>    why: "both entries are in the text"}
      *> control: pb5924-l77-subdivided-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.2.1 p1: "Items and constants in working storage
      *> which bear no hierarchical relationship to one another need
      *> not be grouped into records, provided they do not need to be
      *> further subdivided." They are "noncontiguous elementary
      *> items", and the entry of each "begins with the special
      *> level-number, 77". §1985:VI.5.2.2 p1: data elements in a
      *> hierarchy "must be grouped into records according to the rules
      *> for formation of record descriptions".
      *> The marked line subdivides the level 77 item A. The control
      *> writes A at level 01. (kb/Work PB5924.)
      *> Fails if the entry of level 05 is taken as subordinate to A.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB59246.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     77  A. 05  B PIC X.
       PROCEDURE DIVISION.
       P0.
           DISPLAY "X".
           STOP RUN.
