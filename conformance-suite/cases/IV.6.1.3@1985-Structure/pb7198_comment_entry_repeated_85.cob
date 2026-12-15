      *>--- conformance-case
      *> id: pb7198_comment_entry_repeated_85
      *> rules: [1985-FMT-IV.6.1.3.1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7198: the general format of the Identification
      *> Division structure (§1985:IV.6.1.3.1) writes each paragraph as
      *> "[ comment-entry ] ..." with the ellipsis: the paragraph header
      *> DATE-WRITTEN and the paragraph header SECURITY are each given
      *> comment-entries on several lines. §1985:VI.3.2.1.2 SR1 (cite.py:
      *> OK) "the comment-entry may be contained on one or more lines".
      *> Derivation: the comment-entries of a paragraph are free text
      *> and carry no meaning for the object program, so the program
      *> is accepted and its Procedure Division runs: the DISPLAY shows
      *> RAN.
      *> How it can fail: a compiler that takes the second line of a
      *> comment-entry for a paragraph header or a statement.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7198CE.
       AUTHOR. A WRITER OF TESTS.
       INSTALLATION. THE SUITE.
       DATE-WRITTEN. THE FIRST LINE OF THE DATE
           THE SECOND LINE OF THE DATE
           THE THIRD LINE OF THE DATE.
       DATE-COMPILED. NOT FILLED IN
           BY THE TEST.
       SECURITY. THE FIRST LINE OF THE NOTE
           THE SECOND LINE OF THE NOTE
           THE THIRD LINE OF THE NOTE.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
