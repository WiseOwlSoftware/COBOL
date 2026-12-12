      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb1493-floating-indicator-split
      *> rules: [SR-6.2.3.2-3]
      *> portable: unverified
      *>---
      *> ISO §2023:6.2.3.2 SR3 "All the characters forming a multiple-
      *>   character floating indicator shall be specified on the same
      *>   line" (cite.py --check: OK §2023:6.2.3.2 SR3). The continued line
      *>   ends with * and its continuation line begins with >, so the
      *>   join spells *> that no line holds: COBOL2496 (kb/Work
      *>   PB1493). Before, the text after it vanished as a comment.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1493SP.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500  01 X PIC X(12).
000600 PROCEDURE DIVISION.
000700     MOVE "ABC" TO X *
000800-    > comment here
000900     .
001000     STOP RUN.
      *>--- test
      *> id: pb1359-literal-two-continuation-forms
      *> rules: [SR-6.2.3.2-4]
      *> portable: unverified
      *>---
      *> 6.2.3.2 SR4: 'A given literal shall not be continued with more
      *> than one form of continuation.' The first line continues the
      *> literal with the floating indicator, the next with the
      *> column-7 hyphen (kb/Work PB1359).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1359SR4.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC X(12) VALUE "AB"-
000600-    "CD".
000700 PROCEDURE DIVISION.
000800 DISPLAY X.
000900     STOP RUN.
      *>--- test
      *> id: pb1359-floating-on-fixed-continuation
      *> rules: [SR-6.2.3.2-5]
      *> portable: unverified
      *>---
      *> 6.2.3.2 SR5: 'A floating literal continuation indicator shall
      *> not be specified on a line that contains a fixed literal
      *> continuation indicator.' The continuation line below carries
      *> the column-7 hyphen AND ends in the floating indicator
      *> (kb/Work PB1359).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1359SR5.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC X(80) VALUE "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAA             
000600-    "BC"-
000700     "DE".
000800 PROCEDURE DIVISION.
000900 DISPLAY X.
001000     STOP RUN.
      *>--- test
      *> id: pb1492-continuation-other-quotation-symbol
      *> rules: [SR-6.2.3.2-6]
      *> portable: unverified
      *>---
      *> 6.2.3.2 SR6: the continuation line of a literal opened with a
      *> QUOTATION MARK begins with a quotation mark, not an apostrophe
      *> (kb/Work PB1492).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1492OQ2.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC X(80) VALUE "ABCDE                                      
000600-    'FGH".
000700 PROCEDURE DIVISION.
000800 DISPLAY X.
000900     STOP RUN.
      *>--- test
      *> id: pb1492-continuation-no-quotation-symbol
      *> rules: [SR-6.2.3.2-6, SR-6.3.5-2]
      *> portable: unverified
      *>---
      *> 6.2.3.2 SR6: 'the first nonblank character of each
      *> continuation line shall be the quotation symbol used in the
      *> opening delimiter of the literal.' The continuation line below
      *> starts with FGH (kb/Work PB1492).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1492NQ.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 X PIC X(80) VALUE "ABCDE                                      
000600-    FGH".
000700 PROCEDURE DIVISION.
000800 DISPLAY X.
000900     STOP RUN.
