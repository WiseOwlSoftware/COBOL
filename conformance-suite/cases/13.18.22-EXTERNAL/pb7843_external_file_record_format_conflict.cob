      *>--- conformance-case
      *> id: pb7843_external_file_record_format_conflict
      *> rules: [GR-13.18.22.4-4, GR-13.18.22.4-5, GR-13.18.22.4-6, GR-14.9.4.4-3]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> ISO/IEC 1989:2023 13.18.22.4 GR4 b) (2014 13.18.22.3 GR2 b), 2002 13.16.20.3 GR2 b)): "the data contained in all
      *> record description entries subordinate to that file description entry is external", and GR5 (2014, 2002 GR3): "If
      *> literal-1 is not specified, the externalized name of the file connector or record is the name specified in the
      *> file description entry or the data-name format of the entry-name clause, respectively." Each record of the file is
      *> an external record of its own name, and GR6 (2014, 2002 GR4) compares the descriptions of one record: "the records
      *> shall define the same number of bytes".
      *> 14.8.4.3: "For external data items, the rules specified in 13.18.22, EXTERNAL clause, General rule 6 apply", checked as
      *> a program is activated with EC-EXTERNAL-FORMAT-CONFLICT enabled in both elements (14.8.4.1, 14.9.4.4 GR3 e)).
      *> PB7843G describes R1 alone and as the caller does, so its CALL is successful; PB7843H describes R1 at 20 bytes and
      *> R2 at 10 against the caller's 10 and 20, so its CALL is not, although the two areas are 20 bytes each.
      *> Why it can fail: the records compared as one area, which conflicts for PB7843G and not for PB7843H.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7843F.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7843.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS.
       01  R1 PIC X(10).
       01  R2 PIC X(20).
       PROCEDURE DIVISION.
       P1.
           CALL "PB7843G"
               ON EXCEPTION
                   DISPLAY "G " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "G CALLED"
           END-CALL.
           CALL "PB7843H"
               ON EXCEPTION
                   DISPLAY "H " FUNCTION EXCEPTION-STATUS
               NOT ON EXCEPTION
                   DISPLAY "H CALLED"
           END-CALL.
           STOP RUN.
       END PROGRAM PB7843F.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7843G.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7843.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS.
       01  R1 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM PB7843G.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7843H.
       >>TURN EC-EXTERNAL-FORMAT-CONFLICT CHECKING ON
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT XF ASSIGN TO "PB7843.DAT".
       DATA DIVISION.
       FILE SECTION.
       FD  XF IS EXTERNAL
           RECORD IS VARYING IN SIZE FROM 1 TO 20 CHARACTERS.
       01  R1 PIC X(20).
       01  R2 PIC X(10).
       PROCEDURE DIVISION.
       P1.
           GOBACK.
       END PROGRAM PB7843H.
