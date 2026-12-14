      *>--- conformance-case
      *> id: w85_pb7146_pin_date_compiled_listing
      *> rules: [1985-GR-VI.3.4.4-1]
      *> accept: [85]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7146: NOT PORTABLE. The row is implementor-only
      *> (kb/Work PB7024's refuter upheld it): "The paragraph-name
      *> DATE-COMPILED causes the current date to be inserted during
      *> program compilation. If a DATE-COMPILED paragraph is present,
      *> it is replaced during compilation with a paragraph of the form"
      *> DATE-COMPILED. current date. (§1985:VI.3.4.4 GR1). No statement
      *> can reference the paragraph, so the replacement shows only in
      *> the source listing, and "The meaning of lines and character
      *> positions is defined by the implementor" (§1985:IV.7.1 p1).
      *> This test pins WiseOwl's own listing (docs/CONFORMANCE.md
      *> DOC-A.1-117: "the DATE-COMPILED paragraph prints its
      *> replacement"; the form is DESIGN-listing.md sections 5 and 6.2
      *> and the user guide's listing.md): the replaced paragraph is one
      *> listing row, marked E in column 9, whose source columns (18-97,
      *> the 80 positions of the fixed-form line) keep the line up to
      *> the paragraph word, which stands at column 25 (source position
      *> 8), and then print DATE-COMPILED. YYYY-MM-DD hh:mm:ss +hh:mm.
      *> (the current date is the compilation instant, ISO 8601 local
      *> time with its offset); the comment-entry written, on both of
      *> its lines, is not printed. The instant is the one FUNCTION
      *> WHEN-COMPILED returns, which "must denote the same time as the
      *> compilation date and time" in the listing (§1989:A.2.46.3 RV3),
      *> read at the listing's precision of one second. The test
      *> compiles with its listing (wiseowl/options/<id>.json,
      *> listing=on), which the harness writes beside the assembly as
      *> <id>.lst, and reads every row, a line each (RECORD DELIMITER IS
      *> LINE-SEQUENTIAL, WiseOwl's implementor-name for a
      *> line-delimited file, DOC-A.1-150). Each leg can fail: a
      *> replacement printed twice or not at all, or with another
      *> instant or form, fails leg 1; a row without the E marker or
      *> with the replacement elsewhere fails leg 2; a row that still
      *> prints either written comment-entry line fails leg 3; a missing
      *> listing makes the OPEN fail. The search keys are built from
      *> pieces, so no source row of this program matches them.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85PDCL.
       DATE-COMPILED. ENTRY-FIRST-LINE
           ENTRY-SECOND-LINE.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT LISTING-FILE
               ASSIGN TO "w85_pb7146_pin_date_compiled_listing.lst"
               ORGANIZATION IS SEQUENTIAL
               RECORD DELIMITER IS LINE-SEQUENTIAL.
       DATA DIVISION.
       FILE SECTION.
       FD  LISTING-FILE.
       01  LISTING-LINE PIC X(132).
       WORKING-STORAGE SECTION.
       01  WC PIC X(21).
       01  REPL.
           05  FILLER    PIC X(15) VALUE "DATE-COMPILED. ".
           05  I-YEAR    PIC X(4).
           05  FILLER    PIC X VALUE "-".
           05  I-MONTH   PIC X(2).
           05  FILLER    PIC X VALUE "-".
           05  I-DAY     PIC X(2).
           05  FILLER    PIC X VALUE SPACE.
           05  I-HOUR    PIC X(2).
           05  FILLER    PIC X VALUE ":".
           05  I-MINUTE  PIC X(2).
           05  FILLER    PIC X VALUE ":".
           05  I-SECOND  PIC X(2).
           05  FILLER    PIC X VALUE SPACE.
           05  I-SIGN    PIC X.
           05  I-OFF-H   PIC X(2).
           05  FILLER    PIC X VALUE ":".
           05  I-OFF-M   PIC X(2).
           05  FILLER    PIC X VALUE ".".
       01  REPL-TEXT REDEFINES REPL PIC X(42).
       01  KEY-1.
           05  FILLER    PIC X(6) VALUE "ENTRY-".
           05  FILLER    PIC X(10) VALUE "FIRST-LINE".
       01  KEY-1-TEXT REDEFINES KEY-1 PIC X(16).
       01  KEY-2.
           05  FILLER    PIC X(6) VALUE "ENTRY-".
           05  FILLER    PIC X(11) VALUE "SECOND-LINE".
       01  KEY-2-TEXT REDEFINES KEY-2 PIC X(17).
       01  EOF-FLAG PIC X VALUE "N".
       01  N-REPL PIC 99 VALUE 0.
       01  N-PLACED PIC 99 VALUE 0.
       01  N-WRITTEN PIC 99 VALUE 0.
       01  HITS PIC 99.
       PROCEDURE DIVISION.
       P0.
           MOVE FUNCTION WHEN-COMPILED TO WC.
           MOVE WC (1:4) TO I-YEAR.
           MOVE WC (5:2) TO I-MONTH.
           MOVE WC (7:2) TO I-DAY.
           MOVE WC (9:2) TO I-HOUR.
           MOVE WC (11:2) TO I-MINUTE.
           MOVE WC (13:2) TO I-SECOND.
           MOVE WC (17:1) TO I-SIGN.
           MOVE WC (18:2) TO I-OFF-H.
           MOVE WC (20:2) TO I-OFF-M.
           OPEN INPUT LISTING-FILE.
           PERFORM READ-ROW.
           PERFORM SCAN-ROW UNTIL EOF-FLAG = "Y".
           CLOSE LISTING-FILE.
           IF N-REPL = 1
               DISPLAY "OK   ONE ROW PRINTS THE REPLACED PARAGRAPH"
           ELSE
               DISPLAY "FAIL ROWS PRINTING THE REPLACEMENT: " N-REPL
               DISPLAY "     EXPECTED " REPL-TEXT
           END-IF.
           IF N-PLACED = 1
               DISPLAY "OK   IT IS MARKED E AND STANDS AT COLUMN 25"
           ELSE
               DISPLAY "FAIL MARKED E AT COLUMN 25: " N-PLACED
           END-IF.
           IF N-WRITTEN = 0
               DISPLAY "OK   THE WRITTEN COMMENT-ENTRY IS NOT LISTED"
           ELSE
               DISPLAY "FAIL ROWS PRINTING THE WRITTEN TEXT: "
                   N-WRITTEN
           END-IF.
           STOP RUN.
       READ-ROW.
           READ LISTING-FILE AT END MOVE "Y" TO EOF-FLAG.
       SCAN-ROW.
           MOVE 0 TO HITS.
           INSPECT LISTING-LINE TALLYING HITS FOR ALL REPL-TEXT.
           IF HITS > 0
               ADD HITS TO N-REPL
               IF LISTING-LINE (9:1) = "E"
                   AND LISTING-LINE (25:42) = REPL-TEXT
                   ADD 1 TO N-PLACED
               END-IF
           END-IF.
           MOVE 0 TO HITS.
           INSPECT LISTING-LINE TALLYING HITS FOR ALL KEY-1-TEXT
               HITS FOR ALL KEY-2-TEXT.
           ADD HITS TO N-WRITTEN.
           PERFORM READ-ROW.
