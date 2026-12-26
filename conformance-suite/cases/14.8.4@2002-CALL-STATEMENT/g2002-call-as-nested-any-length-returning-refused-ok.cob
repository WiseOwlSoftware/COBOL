      *>--- conformance-case
      *> id: g2002-call-as-nested-any-length-returning-refused-ok
      *> rules: [2002-SR-14.8.4.2-10]
      *> accept: [2002]
      *> source-format: fixed
      *>---
      *> The control of
      *> g2002-call-as-nested-any-length-returning-refused:
      *> identifier-3 is described PIC X(5). The returning item of
      *> the called program is ANY LENGTH, so it has the length of
      *> identifier-3, and its five characters are returned through
      *> AL to W.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALRCM.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(5) VALUE "ABCDE".
       PROCEDURE DIVISION.
           CALL "G2ALRCA" AS NESTED USING W
           DISPLAY W
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALRCA.
       DATA DIVISION.
       LINKAGE SECTION.
       01 AL PIC X(5).
       PROCEDURE DIVISION USING AL.
           CALL "G2ALRCB" AS NESTED RETURNING AL
           EXIT PROGRAM.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALRCB.
       DATA DIVISION.
       LINKAGE SECTION.
       01 R PIC X ANY LENGTH.
       PROCEDURE DIVISION RETURNING R.
           MOVE "ZYXWV" TO R
           EXIT PROGRAM.
       END PROGRAM G2ALRCB.
       END PROGRAM G2ALRCA.
       END PROGRAM G2ALRCM.
