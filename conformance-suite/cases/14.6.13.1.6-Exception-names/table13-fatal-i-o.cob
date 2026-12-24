      *>--- conformance-case
      *> id: table13-fatal-i-o
      *> rules: [GR-14.6.13.1.6-T13.56, GR-14.6.13.1.6-T13.57,
      *>     GR-14.6.13.1.6-T13.58, GR-14.6.13.1.6-T13.55,
      *>     GR-14.6.13.1.6-T13.48]
      *> accept: {from: 2023}
      *> requires: [A.3-46, A.4.12]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.6.13.1.6 Table 13: "EC-I-O-PERMANENT-ERROR | Fatal |
      *> I-O status "3x"", "EC-I-O-LOGIC-ERROR | Fatal | I-O status
      *> "4x"", "EC-I-O-RECORD-CONTENT | Fatal | I-O status "7x"" and
      *> EC-I-O-LINAGE. An OPEN INPUT of a file that is not present and
      *> not optional gives I-O status 35 (9.1.13.6), a CLOSE of a file
      *> that is not open 42 (9.1.13.7). Which characters give 71 is
      *> the implementor's, so RAISE raises that condition and the
      *> LINAGE one. The declarative of the level-2 name EC-I-O sees
      *> each name; its RESUME statement goes on, because what follows
      *> a fatal I-O status without it is the implementor's.
      *> Fails if a status class raises another name, or if a name is
      *> not subordinate to EC-I-O: its line is then missing.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. T13FIO.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT INFILE ASSIGN TO "NOFILE13.DAT"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  INFILE.
       01  IN-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX VALUE "--".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D1 SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O.
       D1-P.
           DISPLAY FS " " FUNCTION TRIM(FUNCTION EXCEPTION-STATUS)
           MOVE "--" TO FS
           RESUME AT NEXT STATEMENT.
       END DECLARATIVES.
       MAIN SECTION.
       M1.
           OPEN INPUT INFILE
           DISPLAY "AFTER OPEN"
           CLOSE INFILE
           DISPLAY "AFTER CLOSE"
           RAISE EXCEPTION EC-I-O-RECORD-CONTENT
           DISPLAY "AFTER RECORD CONTENT"
           RAISE EXCEPTION EC-I-O-LINAGE
           DISPLAY "AFTER LINAGE"
           STOP RUN.
