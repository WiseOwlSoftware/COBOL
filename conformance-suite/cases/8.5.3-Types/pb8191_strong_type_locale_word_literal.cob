      *>--- conformance-case
      *> id: pb8191_strong_type_locale_word_literal
      *> rules: [GR-8.5.3.1-p7, 2002-GR-8.5.3-p7, 2014-GR-8.5.3-p7]
      *> accept: {from: 2002}
      *> requires: [A.4.9]
      *> source-format: fixed
      *>---
      *> kb/Work PB8191. Locale specifications of two PICTURE clauses
      *> match when "both specify the LOCALE phrase with the same
      *> external identification, where the external identification is
      *> the external-locale-name or literal value associated with a
      *> locale-name" (2002 and 2014 8.5.3, 2023 8.5.3.1).
      *> SUITE-LOCALE-NAME is a word, an external-locale-name, and
      *> SUITE-LOCALE a literal whose value has the characters of that
      *> word. They are one identification, so the two REC-T are
      *> equivalent and the argument conforms to the prototype's
      *> formal parameter. The refused twin is
      *> pb8191-strong-type-locale-differs.
      *> Fails if the word is compared with the literal and its
      *> quotation marks, or never equals a literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8191S IS PROTOTYPE.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LB IS SUITE-LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  TAG PIC X(4).
           05  AMT PIC +9(5).99 LOCALE LB SIZE 14.
       01  P TYPE REC-T.
       PROCEDURE DIVISION USING P.
       END PROGRAM PB8191S.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8191M.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS SUITE-LOCALE-NAME.
       REPOSITORY.
           PROGRAM PB8191S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  TAG PIC X(4).
           05  AMT PIC +9(5).99 LOCALE LA SIZE 14.
       01  R TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO TAG OF R.
           CALL PB8191S USING R.
           DISPLAY "2 " TAG OF R.
           STOP RUN.
       END PROGRAM PB8191M.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8191S.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LB IS SUITE-LOCALE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  TAG PIC X(4).
           05  AMT PIC +9(5).99 LOCALE LB SIZE 14.
       01  P TYPE REC-T.
       PROCEDURE DIVISION USING P.
       SUB-PARA.
           DISPLAY "1 " TAG OF P.
           MOVE "WXYZ" TO TAG OF P.
           GOBACK.
       END PROGRAM PB8191S.
