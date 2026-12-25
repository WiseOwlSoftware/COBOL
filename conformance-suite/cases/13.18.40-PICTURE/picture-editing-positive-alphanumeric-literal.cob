      *>--- conformance-case
      *> id: picture-editing-positive-alphanumeric-literal
      *> rules: [SR-13.18.40.3-9]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: picture-editing-positive-alphanumeric-literal-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.40.3 SR9: "If USAGE IS NATIONAL is specified for
      *> the subject of the entry or if character-string-1 contains the
      *> symbol 'N', literal-1, literal-2, and literal-3 shall be
      *> national literals. Otherwise, literal-1, literal-2, and
      *> literal-3 shall be alphanumeric literals. The total number of
      *> characters in literal-1, literal-2, or literal-3 shall not
      *> exceed 50."
      *> Literal-3, of the POSITIVE phrase, is an alphanumeric literal
      *> for an item of usage national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PICPOSA.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  A PIC L99 EDITING L FOR POSITIVE IS "+" NATIONAL.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
