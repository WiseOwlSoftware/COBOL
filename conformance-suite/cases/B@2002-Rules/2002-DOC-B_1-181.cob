      *>--- conformance-case
      *> id: 2002-DOC-B_1-181
      *> rules: [2002-DOC-B.1-181, 2002-GR-14.8.45.3-12,
      *>    2014-DOC-A.1-200]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:B.1 item 181 (USE statement: the action taken after the
      *> USE procedure when the I-O status indicates a fatal exception
      *> condition). An output test of what no implementor choice
      *> changes. OPEN INPUT of a non-optional file that is not present
      *> sets I-O status 35 (§2002:9.1.12.5 GR4), a fatal
      *> EC-I-O-PERMANENT-ERROR; checking is enabled by the TURN
      *> directive, so the format 3 declarative that names the
      *> condition is executed (§2002:14.8.45.3 GR3e, GR12) with the
      *> status already set (§2002:9.1.12 p1). The declarative ends the
      *> run with STOP RUN, so it does not complete normally
      *> (§2002:14.5.12.1.1 item 1) and the action after it, item 181's
      *> (and §2002:14.5.12.1.2 item 2's: kb/Work PB5727), never
      *> arises. No format 1 declarative covers the file (GR3a, GR3b
      *> would select it first). Expected: BEFORE, IN USE FS=35.
       >>TURN EC-I-O CHECKING ON
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B1181P.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT F ASSIGN TO "nofile181"
               ORGANIZATION IS SEQUENTIAL
               FILE STATUS IS FS.
       DATA DIVISION.
       FILE SECTION.
       FD  F.
       01  F-REC PIC X(10).
       WORKING-STORAGE SECTION.
       01  FS PIC XX VALUE "00".
       PROCEDURE DIVISION.
       DECLARATIVES.
       D-IO SECTION.
           USE AFTER EXCEPTION CONDITION EC-I-O-PERMANENT-ERROR.
       D-IO-P.
           DISPLAY "IN USE FS=" FS.
           STOP RUN.
       END DECLARATIVES.
       MAIN-S SECTION.
       MAIN-P.
           DISPLAY "BEFORE".
           OPEN INPUT F.
           DISPLAY "NOT REACHED".
           STOP RUN.
