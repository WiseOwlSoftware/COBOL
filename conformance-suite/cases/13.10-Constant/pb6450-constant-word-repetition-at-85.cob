      *>--- conformance-case
      *> id: pb6450-constant-word-repetition-at-85
      *> rules: [SR-13.10.3-2]
      *> source-format: fixed
      *>---
      *> kb/Work PB6450 - the refusal below the introducing edition of pb6450_constant_word_repetition.
      *> COBOL-85 has no constant entry (it is COBOL-2002's, §2002:13.9), so a PICTURE repetition
      *> by constant-name is refused at 85 with the constant entry it needs.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6450R85.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 2ND-LEN CONSTANT AS 3.
       01 F2 PIC X(2ND-LEN) VALUE "ABC".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "UNREACHED"
           STOP RUN.
