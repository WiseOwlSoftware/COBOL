      *>--- conformance-case
      *> id: pb8191-strong-type-locale-differs
      *> rules: [GR-8.5.3.1-p7, 2002-GR-8.5.3-p7, 2014-GR-8.5.3-p6,
      *>    2014-GR-8.5.3-p7]
      *> source-format: fixed
      *>---
      *> kb/Work PB8191. Two external identifications, two different
      *> literals: the PICTURE clauses of AMT do not
      *> match, so the two REC-T are not equivalent (2002 and 2014
      *> 8.5.3, 2023 8.5.3.1) and the argument is refused. The
      *> conforming twin is pb8191_strong_type_locale_word_literal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8191T IS PROTOTYPE.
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
       END PROGRAM PB8191T.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8191N.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE LA IS SUITE-LOCALE-2.
       REPOSITORY.
           PROGRAM PB8191T.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T IS TYPEDEF STRONG.
           05  TAG PIC X(4).
           05  AMT PIC +9(5).99 LOCALE LA SIZE 14.
       01  R TYPE REC-T.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "ABCD" TO TAG OF R.
           CALL PB8191T USING R.
           DISPLAY "2 " TAG OF R.
           STOP RUN.
       END PROGRAM PB8191N.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB8191T.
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
       END PROGRAM PB8191T.
