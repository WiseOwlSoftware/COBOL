*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1493_floating_comment_free
*> rules: [SR-6.2.3.2-1, GR-6.5-2, GR-6.5-3]
*> accept: [2002]
*> portable: unverified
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
    GOBACK.
END PROGRAM PB1493FR.
*>--- test
*> id: pb1493-floating-comment-not-separated
*> rules: [SR-6.2.3.2-2]
*> portable: unverified
*>---
*> ISO §2023:6.2.3.2 SR2 "The floating comment indicator of an inline comment
*> shall be preceded by a separator space" (cite.py --check: OK §2023:6.2.3.2
*> 2)). X*> is written with no space: COBOL2495 (kb/Work PB1493).
*> Before, the lexer took it as a comment silently. Free form, so the
*> COBOL-85 run is not refused by the fixed-form-only 2002 gate first.
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1493NS.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(12).
PROCEDURE DIVISION.
    MOVE "ABC" TO X*> comment
    .
    STOP RUN.
*>--- test
*> id: pb1359-floating-continuation-no-quotation-symbol
*> rules: [SR-6.2.3.2-6]
*> portable: unverified
*>---
*> 6.4.2: 'The first nonblank character on the continuation line shall be a
*> quotation symbol matching the quotation symbol used in the opening
*> delimiter' - free form (kb/Work PB1359, PB1492).
IDENTIFICATION DIVISION.
PROGRAM-ID. PB1359FNQ.
DATA DIVISION.
WORKING-STORAGE SECTION.
01 X PIC X(12) VALUE "AB"-
   CD".
PROCEDURE DIVISION.
DISPLAY X.
    STOP RUN.
