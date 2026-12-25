      *>--- conformance-case
      *> id: cobol_words_undefine_picture_leaves_pic
      *> rules: [GR-7.3.10.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:7.3.10.4 GR3: when the UNDEFINE option is specified, "any
      *> syntax requiring the use of the COBOL word that is the content
      *> of literal-3 shall not be available for use in this compilation
      *> group". PIC is a reserved word of its own, which the directive
      *> does not name, so the clause may still be written with it.
      *> The control of
      *> pb1372-cobol-words-undefined-picture-syntax-withdrawn.
       >>COBOL-WORDS UNDEFINE "PICTURE"
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CWPIC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(3).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "ABC" TO X
           DISPLAY X
           STOP RUN.
