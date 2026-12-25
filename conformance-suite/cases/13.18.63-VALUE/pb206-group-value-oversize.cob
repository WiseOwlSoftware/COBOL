*>--- conformance-case
*> id: pb206-group-value-oversize
*> rules: [SR-13.18.63.3-4, 2014-SR-13.18.63.2-4, 2002-SR-13.16.61.2-4]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: pb206_value_size_alphanumeric
*> source-format: free
*>---
      *> ISO 13.18.63.3 SR4, sentence 3: "Alphanumeric literals in the VALUE clause of an alphanumeric group
      *> item shall not exceed the size of the group item."  GZ is an alphanumeric group item (13.18.29.4 GR3;
      *> 8.5.2.1) of FOUR character positions - O1's two plus O2's two - and "ABCDEF" is six.
      *> MEASURED BEFORE THIS SCREEN (kb/Work PB206, on c86e0bf1): this program compiled CLEAN and `DISPLAY GZ`
      *> printed ABCD - the literal SILENTLY TRUNCATED, with no diagnostic.  The rule is a "shall", so the only
      *> conforming response is a compile-time rejection; a truncating store is the answer to a question the
      *> standard does not ask.  Not dialect-gated: SR4 carries this sentence at every edition, and so does its NUMERIC-EDITED sibling arm (COBOL1570, kb/Work PB4610); Annex E.2
      *> item 27 is no size change.
      *> The conforming boundary - a literal of EXACTLY the group's size, and the `ALL "literal"` form that
      *> 8.3.3.6.4 GR2 repeats and truncates BY RULE - is pinned by 85/pb206_value_size_alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB206N2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 GZ VALUE "ABCDEF". *> <<
          05 O1 PIC X(2).
          05 O2 PIC X(2).
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY O1
           STOP RUN.
