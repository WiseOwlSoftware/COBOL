      *>--- conformance-case
      *> id: 2002-SR-8_4_1_1-p3-legal
      *> rules: [2002-SR-8.4.1.1-p3]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2002:8.4.1.1 p3 (Uniqueness of reference). An output test: the
      *> program must translate and run at 2002 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-REC EXTERNAL.
          05 EXT-FLD PIC X(5).
       01 G-NAME PIC X(5) GLOBAL VALUE "OUTER".
       01 G-OTHER PIC X(5) GLOBAL VALUE "OTHER".
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE "SHARE" TO EXT-FLD
           DISPLAY G-NAME
           CALL "INNERPGM"
           DISPLAY G-NAME
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERPGM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 EXT-REC EXTERNAL.
          05 EXT-FLD PIC X(5).
       01 G-NAME PIC X(5) VALUE "INNER".
       PROCEDURE DIVISION.
       INNER-PARA.
           DISPLAY G-NAME
           DISPLAY G-OTHER
           DISPLAY EXT-FLD
           EXIT PROGRAM.
       END PROGRAM INNERPGM.
       END PROGRAM OUTERPGM.
