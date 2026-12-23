      *>--- conformance-case
      *> id: pb7908-replace-hexadecimal-literal-flagged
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
      *> The line whose sequence number area reads << holds a
      *> hexadecimal alphanumeric literal with a character that is no
      *> hexadecimal digit (8.3.3.2.3 SR5); REPLACE would write X"41".
       >>DEFINE VV AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7908HEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       REPLACE ==X"ZZ"== BY ==X"41"==.
<<     01 H PIC X VALUE X"ZZ".
       PROCEDURE DIVISION.
           DISPLAY "DONE"
           STOP RUN.
