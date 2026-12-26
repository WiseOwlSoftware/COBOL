      *>--- conformance-case
      *> id: 2014-SR-13_18_39_2-6
      *> rules: [2014-SR-13.18.39.2-6, 2002-SR-13.16.37.2-6,
      *>    SR-13.18.39.3-6]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: page-integers-with-phrases-omitted-control
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2023:13.18.39.3 SR6 (§2014:13.18.39.2 SR6, §2002:13.16.37.2
      *> SR6): the integers "shall be greater than zero. Wherever
      *> specified, they shall be in ascending order, with equality
      *> allowed."
      *> HEADING is 5 and LAST DETAIL is 3; the two integers that stand
      *> between them in the order, FIRST DETAIL and LAST CONTROL
      *> HEADING, are not specified. Fails if each integer is compared
      *> only with the one of the next phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P7S3PGA.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "P7S3PG.TXT".
       DATA DIVISION.
       FILE SECTION.
       FD  RPF REPORT IS RP.
       REPORT SECTION.
<<     RD  RP PAGE LIMIT 9 HEADING 5 LAST DETAIL 3.
       01  DL TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC X VALUE "D".
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "TRANSLATED".
           STOP RUN.
