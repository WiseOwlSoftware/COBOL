*>--- conformance-case
*> id: pb1493_floating_comment_free
*> rules: [SR-6.2.3.2-1, GR-6.5-2, GR-6.5-3, SR-6.2.3.1-p1,
*>    SR-6.4.2-p1, SR-6.4.4.1-p1, GR-6.4.4.1-p3, SR-6.4.4.1-p4,
*>    SR-6.4.4.2-p1, SR-6.4.4.3-p1, 2014-GR-6.2.2-T1.1,
*>    2014-SR-6.2.2.1-1, 2014-SR-6.2.2.1-2, 2014-GR-6.5-2,
*>    2014-GR-6.5-3, 2014-SR-6.4.3-p4, 2014-SR-8.1.1-p3,
*>    2014-SR-6.4.3.1-p1, 2014-SR-6.4.3.2-p1, 2014-SR-8.1.2-p1, 2002-SR-6.3.1-p1,
*>    2014-SR-6.4.1-p1, 2002-SR-6.1.2.1-1, 2002-GR-6.4-2,
*>    2002-GR-6.4-3, 2002-SR-6.1.2-p1, 2014-SR-6.2.2-p1,
*>    2002-SR-6.3.3-p1, 2014-SR-6.4.3-p1, 2002-SR-6.3.3.1-p1,
*>    2002-SR-6.3.3.2-p1, 2002-SR-8.1.1-p3]
*> accept: {from: 2002}
*> source-format: free
*>---
>>SOURCE FORMAT FREE
*> kb/Work PB1493 - free form: a comment line between PIC and its
*> character-string, *> directly followed by text (§2023:6.2.3.2 SR1 "a space
*> is implied immediately following a floating comment indicator"), and
*> quotation symbols in comment-text; §2023:6.5 2)/3) remove every comment
*> before any later stage (the lexer picture mode included) sees it.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1493FR.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 W-P PIC
*> a comment line between PIC and its character-string
   X(4) VALUE "PQRS". *>directly followed by comment-text
01 W-L PIC X(4) VALUE '*>''X'. *> a quote " in comment-text
PROCEDURE DIVISION.
    DISPLAY "[" W-P "]" *> an inline comment
    DISPLAY "[" W-L "]".
    STOP RUN.
