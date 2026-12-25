      *>--- conformance-case
      *> id: pb1372-cobol-words-undefined-picture-syntax-withdrawn
      *> rules: [GR-7.3.10.4-3]
      *> flag: {kind: syntax, at: {from: 2023}, why: "an entry with
      *>    PICTURE X(3) has no form of the general format once PICTURE
      *>    is no reserved word"}
      *> control: cobol_words_undefine_picture_leaves_pic
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR3: when the UNDEFINE option is specified, "any
      *> syntax requiring the use of the COBOL word that is the content
      *> of literal-3 shall not be available for use in this compilation
      *> group". PICTURE is withdrawn, so it is no word of the PICTURE
      *> clause in the marked line (kb/Work PB1372).
      *> Fails if the marked line is accepted in silence.
       >>COBOL-WORDS UNDEFINE "PICTURE"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1372N.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 X PICTURE X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X
           DISPLAY X
           STOP RUN.
