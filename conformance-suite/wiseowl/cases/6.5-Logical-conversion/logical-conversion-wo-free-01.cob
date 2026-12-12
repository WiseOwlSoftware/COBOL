*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb3245-free-comment-entry-ends-at-line-end
*> rules: [GR-6.5-5]
*> portable: unverified
*>---
*> kb/Work PB3245 review R1-1, docs/CONFORMANCE.md D-CE1 - a free-form
*>   comment-entry is the rest of its header line and no more (GnuCOBOL
*>   3.2's -free reading, CLAUDE.md rule 1: free form has no Area A to
*>   end it the way COBOL-85 ended a fixed-form one). The second line
*>   below is therefore program text again, and 'friends' is no
*>   paragraph of the IDENTIFICATION DIVISION (COBOL1971). GnuCOBOL 3.2
*>   -free refuses the same program at the same line.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3245CL.
AUTHOR. Pat O'Brien and
   friends.
PROCEDURE DIVISION.
    DISPLAY "OK".
    STOP RUN.
*>--- test
*> id: pb3245_free_comment_entry_is_commentary
*> rules: [GR-6.5-5]
*> accept: [85]
*> portable: unverified
*>---
*> kb/Work PB3245 review R1-1, docs/CONFORMANCE.md D-CE1 - a free-form
*>   comment-entry is commentary, as a fixed-form one is: the paragraph
*>   header stays program text and the rest of its line is discarded,
*>   so no character of the entry reaches the lexer. Each entry below
*>   is text the token rules would refuse as program text: an
*>   apostrophe in a name (an unclosed literal, COBOL5563), an unclosed
*>   quotation mark, a comma and a semicolon with no space after them
*>   (COBOL2631), a hexadecimal literal with non-hex digits (COBOL2630),
*>   and a paragraph word with no period and a period inside the entry
*>   (the REMARKS paragraph is in no edition: kb/Work PB5026).
*>   No edition has both free form and a comment-entry, so the entry's
*>   end is GnuCOBOL 3.2's -free reading (CLAUDE.md rule 1): the rest of
*>   the header line. Accepted at 85, where the paragraphs exist.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB3245CE.
AUTHOR. Pat O'Brien.
  INSTALLATION. Joe's "big program.
DATE-WRITTEN. Smith,J"r" X;Y.
DATE-COMPILED. X"ZZ" B"12".
SECURITY no period after the paragraph word. J. Smith.
PROCEDURE DIVISION.
    PB4305-LEAD.
    DISPLAY "OK".
    EXIT PROGRAM.
END PROGRAM PB3245CE.
