      *>--- conformance-case
      *> id: pb5887-replace-pseudo-text-debugging-line
      *> rules: [1985-GR-XII.3.4-11]
      *> accept: [85]
      *> portable: unverified
      *> source-format: fixed
      *>---
      *> NOT PORTABLE: §1985:XII.3.4 GR11 may be read to put a line that
      *> REPLACE introduces on a line like that of the replaced text, a
      *> source line here; that a debugging line of pseudo-text-2 stays
      *> one is the choice of WiseOwl COBOL
      *> (D-85-REPLACE-DEBUGGING-LINES).
      *> kb/Work PB5887. Whether a line written as a debugging line in
      *> REPLACE pseudo-text-2 stays one the 1985 text leaves open:
      *> "the indicator area of the introduced lines contains the same
      *> character as the line on which the text being replaced begins"
      *> (§1985:XII.3.4 GR11) can be read to make it a source line when
      *> the replaced text begins on one (reading P), or, as the same
      *> sentence must be read in COPY beside §1985:XII.2.4 GR9's "only
      *> those text words that are specified on debugging lines where the
      *> debugging line is within pseudo-text-2 appear on debugging lines
      *> in the resultant program", to speak only of the additional lines
      *> (reading Q); "Debugging lines are permitted in pseudo-text"
      *> (§1985:XII.3.4 GR8) does not choose. CLAUDE.md rule 1's
      *> precedence chooses Q, as GnuCOBOL does (determination
      *> D-85-REPLACE-DEBUGGING-LINES), and "After all COPY and REPLACE
      *> statements have been processed, a debugging line will be
      *> considered to have all the characteristics of a comment line, if
      *> the WITH DEBUGGING MODE clause is not specified" (§1985:VI.7.3).
      *> STMTS and ONLYD are replaced on source lines; the program has no
      *> WITH DEBUGGING MODE, so S1, S2 and S3 are displayed, D1, D2 and
      *> D3 are not, and neither ADD runs (N=1). ONLYD's debugging line
      *> also ends the pseudo-text on its own line. Why it can fail: a
      *> REPLACE that takes reading P displays D1, D2, D3 and N=4.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5887R.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-N PIC 9 VALUE 1.
       01  WS-N-E PIC X.
       PROCEDURE DIVISION.
           REPLACE ==STMTS== BY ==DISPLAY "S1"
      D    DISPLAY "D1"
           DISPLAY "S2"
      D    ADD 1 TO WS-N
           DISPLAY "S3"==
                   ==ONLYD== BY ==
      D    DISPLAY "D2" DISPLAY "D3"
      D    ADD 2 TO WS-N ==.
       M-1.
           STMTS
           ONLYD
           MOVE WS-N TO WS-N-E
           DISPLAY "N=" WS-N-E.
           STOP RUN.
