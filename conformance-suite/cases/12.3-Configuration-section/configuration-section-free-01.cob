*>--- conformance-file
*> source-format: free
*>---
*>--- test
*> id: pb1508-configuration-paragraph-out-of-order
*> rules: [FMT-12.3.2]
*> portable: unverified
*>---
      *> ISO 12.3.2 prints SOURCE-COMPUTER, OBJECT-COMPUTER, SPECIAL-NAMES and REPOSITORY in that sequence,
      *> each in its own bracket, and 12.3.3 never frees the order, so 5.2.1 binds it. kb/Work PB1508's
      *> sibling arm: SPECIAL-NAMES written before SOURCE-COMPUTER compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1508NE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.
       SOURCE-COMPUTER. PB1508-COMPUTER.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb1508-configuration-paragraph-repeated
*> rules: [FMT-12.3.2]
*> portable: unverified
*>---
      *> ISO 12.3.2 encloses each configuration-section paragraph in its own bracket with no ellipsis, so
      *> each is written at most once (5.2.6.2, 5.2.7). kb/Work PB1508's sibling arm: compiled clean.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1508NF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. PB1508-ONE.
       SOURCE-COMPUTER. PB1508-TWO.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
*>--- test
*> id: pb829-configuration-unrecognized-paragraph
*> rules: [FMT-12.3.2]
*> portable: unverified
*>---
      *> kb/Work PB829 - the CLOSED ISO 12.3.2 general format.  ONE grammar rule -
      *> `genericClause : IDENTIFIER (IDENTIFIER|literal)*`, described in the grammar as a
      *> "vendor/extension hook" - was wired into SIX sites spanning EIGHT closed general formats, and
      *> every one of them swallowed any word run the format does not define, at every edition and every
      *> strictness, with no diagnostic anywhere.  This program compiled CLEAN and RAN, with WIBBLE simply
      *> discarded.  ISO 4.2.2 makes a general format the definition of what may be written ("An
      *> implementation shall provide a warning mechanism ... to indicate violations of the general formats
      *> and the explicit syntax rules of standard COBOL"), so the word is now NAMED: COBOL1971.
      *> The 12.3.2 clause list was RENDERED from the printed page (PDF p313 / folio 283) before it was
      *> closed - closing a list against the lossy OCR diagram would REJECT LEGAL SOURCE, which is strictly
      *> worse than the silence it replaces.
      *> Rejected at 85 as well as 2023: the general format is a closed list in every edition of the
      *> standard, and neither WIBBLE nor WOBBLE is a reserved word at any of them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB829CF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       WIBBLE WOBBLE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "SHOULD NOT COMPILE"
           STOP RUN.
