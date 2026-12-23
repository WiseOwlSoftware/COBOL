      *>--- conformance-case
      *> id: pb7908_replace_correct_elements
      *> rules: [SR-7.2.1-p2, 2014-SR-7.2-p2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> kb/Work PB7908 - an element that shall be correct as written
      *> is not made correct by a replacing action.
      *> 7.2.1: "The following elements and the separators required to
      *> distinguish them shall be syntactically correct in the initial
      *> source text and library text: ... alphanumeric, boolean, and
      *> national literals ... constant entries specifying a FROM
      *> phrase". COBOL-2002 7.1 and COBOL-2014 7.2 say the same.
      *> The control of the pb7908 refusals: each element is correct as
      *> it is written, so replacing words in and around it is allowed.
      *> EXPECTED OUTPUT, DERIVED (why each leg can fail):
      *>   FIVE  words of the entry are replaced, and the name after
      *>         FROM is a compilation-variable-name as written.
      *>   B     X"41" is replaced by X"42".
       >>DEFINE VV AS 5
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7908CTL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       REPLACE ==CN CONSTANT== BY ==CN CONSTANT GLOBAL==
               ==X"41"== BY ==X"42"==.
       01 CN CONSTANT FROM VV.
       01 H PIC X VALUE X"41".
       PROCEDURE DIVISION.
           IF CN = 5 DISPLAY "FIVE" ELSE DISPLAY "OTHER" END-IF
           IF H = X"42" DISPLAY "B" ELSE DISPLAY "NOT B" END-IF
           STOP RUN.
