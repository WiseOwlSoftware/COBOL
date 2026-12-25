      *>--- conformance-case
      *> id: invalid-on-a-message-tag
      *> rules: [SR-13.18.31.3-1]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: invalid-on-a-message-tag-ok
      *> requires: [A.3-4, A.4.14]
      *> source-format: fixed
      *>---
      *> §2023:13.18.31.3 SR1: the subject of an INVALID clause shall not be of
      *> class message-tag.
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INVMTAG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  Z PIC X VALUE "N".
<<     01  X USAGE MESSAGE-TAG INVALID WHEN Z = "Q".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "OK"
           STOP RUN.
