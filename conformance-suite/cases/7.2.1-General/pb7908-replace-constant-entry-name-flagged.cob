      *>--- conformance-case
      *> id: pb7908-replace-constant-entry-name-flagged
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb7908_replace_correct_elements
      *> source-format: fixed
      *>---
      *> kb/Work PB7908 - an element that shall be correct as written
      *> is not made correct by a replacing action.
      *> 7.2.1: "The following elements and the separators required to
      *> distinguish them shall be syntactically correct in the initial
      *> source text and library text: ... alphanumeric, boolean, and
      *> national literals ... constant entries specifying a FROM
      *> phrase". COBOL-2002 7.1 and COBOL-2014 7.2 say the same.
      *> The line whose sequence number area reads << is a constant
      *> entry with D:N: where the format prints constant-name-1
      *> (13.10.2); REPLACE would make the name D1 of it.
       >>DEFINE VV AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7908NAM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       REPLACE ==D:N:== BY ==D1==.
<<     01 D:N: CONSTANT FROM VV.
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
