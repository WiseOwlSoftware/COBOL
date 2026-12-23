      *>--- conformance-case
      *> id: GR-8_2_1-p5
      *> rules: [GR-8.2.1-p5]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.2.1 p5: a locale set by the caller has no effect where no
      *> locale feature is used: native comparison, case and editing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOLEF.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           LOCALE TR IS "tr-TR".
       PROCEDURE DIVISION.
       MAIN-P.
           SET LOCALE LC_ALL TO TR
           CALL "NOLOC"
           STOP RUN.
       END PROGRAM NOLEF.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOLOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A PIC X VALUE "a".
       01 B PIC X VALUE "B".
       01 I PIC X VALUE "i".
       01 N PIC 9V99 VALUE 1.5.
       01 ED PIC Z.99.
       PROCEDURE DIVISION.
       P1.
           IF A > B DISPLAY "NATIVE" ELSE DISPLAY "LOCALE" END-IF
           DISPLAY FUNCTION UPPER-CASE(I)
           MOVE N TO ED
           DISPLAY ED
           GOBACK.
       END PROGRAM NOLOC.
