      *>--- conformance-case
      *> id: pb7945_program_name_hides_container_global_data_item
      *> rules: [GR-8.4.6.1-p1, 2014-GR-8.4.5-p1]
      *> flag: {kind: syntax, at: {from: 85}, why: "which declaration
      *>     a name refers to is read in the text"}
      *> control: pb7945_paragraph_name_beside_container_global_data_item
      *> source-format: fixed
      *>---
      *> kb/Work PB7945 - 8.4.6.1: "When identically named items exist,
      *> a source element's reference to such a name, even when it is a
      *> different type of user-defined word, is to the item which that
      *> source element describes rather than to the item, possessing
      *> the same name, described in another source element". COBOL-85:
      *> X.1.3.8; COBOL-2002 and 2014: 8.4.5, the same words.
      *> The PROGRAM-ID paragraph of the contained program declares
      *> PB7945NIN as its program-name (8.4.6.3), so the PB7945NIN of
      *> its MOVE statement (its sequence number area reads <<) is that
      *> program-name, which is no identifier.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PB7945NIN IS GLOBAL PIC X(3) VALUE "out".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "PB7945NIN".
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7945NIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(3).
       PROCEDURE DIVISION.
       M.
<<         MOVE PB7945NIN TO W.
           EXIT PROGRAM.
       END PROGRAM PB7945NIN.
       END PROGRAM PB7945N.
