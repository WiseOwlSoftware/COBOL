*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: replace_partial_pseudo_text
*> rules: [GR-7.2.4.4-3]
*> accept: [2002]
*> portable: unverified
*>---
      *> kb/Work R36 - the ISO partial-word replacement subset, pinned: 7.2.2's REPLACE with
      *> LEADING/TRAILING PSEUDO-TEXT operands - replace, the trailing form, and delete (empty
      *> pseudo-text-2, via a second REPLACE statement swapping the active set mid-source). The
      *> GCOS/ACU vendor spellings (literal partial-words, BY SPACES deletion) are a different
      *> construct: never legal ISO in any edition (see R36/R39 in kb/Work).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R36PSEUDO.
       REPLACE LEADING ==PRE-== BY ==NEW-==
               TRAILING ==-OLD== BY ==-NXT==.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PRE-VAR1 PIC X(2) VALUE "AB".
       01 VAR2-OLD PIC X(2) VALUE "CD".
       REPLACE LEADING ==DEL-== BY ====.
       01 DEL-VAR3 PIC X(2) VALUE "EF".
       PROCEDURE DIVISION.
           DISPLAY NEW-VAR1
           DISPLAY VAR2-NXT
           DISPLAY VAR3.
           GOBACK.
END PROGRAM R36PSEUDO.
*>--- test
*> id: pb1356-replace-produces-comment
*> rules: [GR-7.2.4.4-9]
*> portable: unverified
*>---
*> ISO §2023:7.2.4.4 GR9 "The text produced as a result of processing a
*> REPLACE statement shall not contain a COPY statement, a REPLACE
*> statement, a SOURCE FORMAT directive, a comment, or a blank line"
*> (cite.py --check: OK §2023:7.2.4.4 GR9). LEADING ==Q== BY ==*== turns
*> the text-word Q>1 into *>1, a comment that would swallow the rest
*> of the line: COBOL2574 (kb/Work PB1356). Pinned from 2002, the
*> introducing edition of the partial-word phrase is kb/Work PB1670.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1356RC.
       PROCEDURE DIVISION.
           REPLACE LEADING ==Q== BY ==*==.
           DISPLAY "A" Q>1 "B".
           STOP RUN.
*>--- test
*> id: pb1356-replace-produces-replace
*> rules: [GR-7.2.4.4-9]
*> portable: unverified
*>---
*> ISO §2023:7.2.4.4 GR9 "The text produced as a result of processing a
*> REPLACE statement shall not contain a COPY statement, a REPLACE
*> statement, a SOURCE FORMAT directive, a comment, or a blank line"
*> (cite.py --check: OK §2023:7.2.4.4 GR9). XX1 is replaced by the word
*> REPLACE: COBOL2574 (kb/Work PB1356). Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1356RR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
           REPLACE ==XX1== BY ==REPLACE==.
           XX1 ==AAA== BY ==BBB==.
           DISPLAY AAA.
           STOP RUN.
*>--- test
*> id: pb1358-replace-not-preceded-by-space
*> rules: [SR-7.2.4.3-2]
*> portable: unverified
*>---
*> ISO §2023:7.2.4.3 SR2 "A REPLACE statement shall be preceded by a space
*> except when it is the first statement in a compilation group"
*> (cite.py --check: OK §2023:7.2.4.3 SR2). REPLACE written directly after a
*> left parenthesis is COBOL2449 (kb/Work PB1358). Fixed form.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1358SP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
           DISPLAY (REPLACE ==XX1== BY ==AAA==.
           DISPLAY XX1.
           STOP RUN.
*>--- test
*> id: replace-literal-partial-word
*> rules: [SR-7.2.4.3-7]
*> portable: unverified
*>---
      *> kb/Work R39 - REPLACE's operands were never literals in ANY ISO edition: the 7.2.4.2
      *> general format admits ==pseudo-text== / ==partial-word== operands only, and 7.2.4.3 SR7
      *> bars alphanumeric/boolean/national literals as partial-words explicitly. The GCOS/ACU
      *> spelling below (GnuCOBOL gates it behind -fpartial-replace-when-literal-src) used to be
      *> silently HALF-PARSED - no diagnostic on the statement, nothing applied, and the failure
      *> surfaced downstream as an unrelated undefined-reference on the never-replaced name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R39NEG.
       REPLACE LEADING "PREFIX-" BY SPACES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PREFIX-VAR1 PIC X(2) VALUE "OK".
       PROCEDURE DIVISION.
           DISPLAY VAR1.
           STOP RUN.
