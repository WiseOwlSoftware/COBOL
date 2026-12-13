      *>--- conformance-case
      *> id: pb7028_identification_paragraphs_85
      *> rules: [1985-SR-IV.6.1.2-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:IV.6.1.2 p1 (cite.py: OK): "Paragraph
      *> headers identify the type of information contained in the
      *> paragraph. The name of the program must be given in the first
      *> paragraph, which is the PROGRAM-ID paragraph. The other
      *> paragraphs are optional and may be included in this division
      *> at the user's choice, in order of presentation shown by the
      *> format below." The format's order is PROGRAM-ID, AUTHOR,
      *> INSTALLATION, DATE-WRITTEN, DATE-COMPILED, SECURITY
      *> (§1985:IV.6.1.3, the Identification Division structure).
      *> The program gives the PROGRAM-ID paragraph first, then
      *> AUTHOR, DATE-WRITTEN and SECURITY in the format's order, with
      *> comment-entries; INSTALLATION and DATE-COMPILED are left out,
      *> which the rule allows (they are optional).
      *> Derivation: the other paragraphs are optional and their
      *> comment-entries are free text, so the program is accepted and
      *> its Procedure Division runs: the DISPLAY shows RAN.
      *> How it can fail: a compiler that requires a paragraph other
      *> than PROGRAM-ID, rejects a comment-entry, or refuses the
      *> omission of a paragraph that sits between two present ones.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028IDP.
       AUTHOR. A WRITER OF TESTS.
       DATE-WRITTEN. THE TWELFTH OF DECEMBER.
       SECURITY. NONE AT ALL.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "RAN".
           STOP RUN.
