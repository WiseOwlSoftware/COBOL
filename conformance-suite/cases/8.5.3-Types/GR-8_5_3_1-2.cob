      *>--- conformance-case
      *> id: GR-8_5_3_1-2
      *> rules: [GR-8.5.3.1-2, GR-8.5.3.1-p6, GR-8.5.3.1-p1]
      *> accept: {from: 2023}
      *> source-format: fixed
      *>---
      *> §2023:8.5.3.1 GR2 (Types). An output test: the program must
      *> translate and run at 2023 and DISPLAY exactly the lines its
      *> .out holds, the outcome the rule requires. Placed from written
      *> and run by the 2023 hand audit of the API drafts (corrected
      *> against the 2023 text, §2023:14.9.4.3 SR10) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Fails if two equivalent type declarations are taken for
      *> different types (refused), or period and comma are matched as
      *> other symbols.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPESUB-P AS "TYPESUB" IS PROTOTYPE.
       DATA DIVISION.
       LINKAGE SECTION.
       01  REC-T TYPEDEF STRONG.
           05  AMT PIC 9,999.99.
       01  P TYPE REC-T.
       PROCEDURE DIVISION USING BY REFERENCE P.
       END PROGRAM TYPESUB-P.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPEQ.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
           PROGRAM TYPESUB-P AS "TYPESUB".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T TYPEDEF STRONG.
           05  AMT PIC 9,999.99.
       01  R1 TYPE REC-T.
       PROCEDURE DIVISION.
           MOVE 1234.5 TO AMT OF R1
           CALL TYPESUB-P USING BY REFERENCE R1
           STOP RUN.
       END PROGRAM TYPEQ.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. TYPESUB AS "TYPESUB".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  REC-T TYPEDEF STRONG.
           05  AMT PIC 9,999.99.
       LINKAGE SECTION.
       01  P TYPE REC-T.
       PROCEDURE DIVISION USING BY REFERENCE P.
           DISPLAY AMT OF P
           GOBACK.
       END PROGRAM TYPESUB.
