*>--- conformance-case
*> id: pb6214-picture-floating-extended-beside-floating-currency
*> rules: [GR-13.18.40.5-6, SR-13.18.40.3-27]
*> source-format: free
*> portable: unverified
*>---
      *> kb/Work PB6214 - ISO 1989:2023 13.18.40.5 GR6 makes the currency symbol and the extended editing sign
      *> control symbols floating insertion symbols, and 13.18.40.3 SR27 admits ONE floating insertion string in
      *> character-string-1 (NOTE 5: +++$$$ is invalid). A floating string of an extended symbol beside a floating
      *> string of the currency symbol is two floating insertion strings, in either order:
      *> PE01 LL$$9 - the extended string first.
      *> PE02 $$LL9 - the currency string first.
      *> COBOL1934, 2023 only (the EDITING phrase is a COBOL-2023 introduction, Annex E.3.3 item 19).
      *> The fixed single currency symbol beside the extended string ($LL99) stays legal:
      *> pb6177_picture_floating_extended_after_insertion_2023.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6214NEG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 PE01 PIC LL$$9 EDITING L FOR NEGATIVE IS "-".
       01 PE02 PIC $$LL9 EDITING L FOR NEGATIVE IS "-".
       PROCEDURE DIVISION.
           STOP RUN.
