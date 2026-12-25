      *>--- conformance-case
      *> id: dde-blank-when-zero-on-a-group
      *> rules: [2002-SR-13.14.2-11, 2014-SR-13.16.2-11, SR-13.16.3-11,
      *>    1985-GR-VI.5.3.4-1]
      *> flag: {kind: syntax, at: {from: 85},
      *>    why: "the BLANK WHEN ZERO clause and the subordinate entries
      *>    that make the item a group are both in the source text"}
      *> control: dde-blank-when-zero-on-a-group-ok
      *> source-format: fixed
      *>---
      *> §2023:13.16.3 SR11 (§2002:13.14.2 SR11): the BLANK WHEN ZERO
      *> clause may be specified only for an elementary data item.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDEBWZG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  G BLANK WHEN ZERO.
           05  B PIC 9(4).
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
