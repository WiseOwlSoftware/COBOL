      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: pb4788-header-out-of-order-after-a-screen-entrys-level-number
      *> rules: [FMT-13.9.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4788.  13.2.1 prints LINKAGE SECTION before the SCREEN SECTION, which is last, so no period lets LINKAGE
      *> SECTION follow the screen section: the level-number is a dangling entry and the header is out of order.  It is the
      *> report 01 FILE SECTION. draws in the working-storage section (COBOL0001), never the syntax-kind refusal COBOL5506
      *> that listed every clause of the screen entry as "expected".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4788S.
       DATA DIVISION.
       SCREEN SECTION.
       01 LINKAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
      *>--- test
      *> id: pb4933-screen-section-with-an-item-named-screen
      *> rules: [FMT-13.9.2]
      *> portable: unverified
      *>---
      *> kb/Work PB4933 - at COBOL-85, where 8.9 leaves SCREEN free, a screen item named SCREEN
      *> is a user-defined word, and the SCREEN SECTION (§2023:13.9.2), a COBOL-2002 facility this
      *> compiler declines (Annex A.4.2, docs/CONFORMANCE.md section 5), draws the same named
      *> refusal COBOL1560 as without the item.
      *> The reservation gate retypes the declared free word to a user-defined word, but gives
      *> the header back its keyword where its user-word reading fails (kb/Work PB4933, PB4958).
      *> Fails if the header draws COBOL0001 "unexpected 'SCREEN'".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4933S.
       DATA DIVISION.
       SCREEN SECTION.
       01 SCREEN LINE 1.
       01 S2 BLANK SCREEN.
       01 S3 ERASE SCREEN.
       PROCEDURE DIVISION.
       P1.
           STOP RUN.
