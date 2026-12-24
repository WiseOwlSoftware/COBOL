      *>--- conformance-case
      *> id: suite14_procedure_header_phrase_order
      *> rules: [FMT-14.2.1, 2014-FMT-14.2.1, 2002-FMT-14.1.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The general format of the procedure division header writes the
      *> using-phrase, the RETURNING phrase and the RAISING phrase in
      *> this order, and the header has all three.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W336U16.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X VALUE "A".
       01 V PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "W336U16N" AS NESTED USING W RETURNING V
           DISPLAY W V
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W336U16N.
       DATA DIVISION.
       LINKAGE SECTION.
       01 L PIC X.
       01 M PIC X.
       PROCEDURE DIVISION USING L RETURNING M
           RAISING EC-USER-SUITE.
       MAIN-P.
           MOVE "R" TO M
           GOBACK.
       END PROGRAM W336U16N.
       END PROGRAM W336U16.
