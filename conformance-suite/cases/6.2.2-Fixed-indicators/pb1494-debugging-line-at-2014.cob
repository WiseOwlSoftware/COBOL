      *>--- conformance-case
      *> id: pb1494-debugging-line-at-2014
      *> rules: [2014-SR-6.2.1-p1, 2014-GR-6.3.2-p1, SR-6.2.2-p1,
      *>    GR-6.3.3-p1]
      *> flag: {kind: syntax, at: {from: 2014}, why: "D stands in the
      *>    indicator area of the source text"}
      *> control: fixed_form_indicators
      *> source-format: fixed
      *>---
      *> ISO 6.2.2 lists no D fixed indicator at COBOL-2023; kb/Work
      *> R61: the debugging line is accepted at 85, obsolete at 2002
      *> and removed at 2014 (kb/Work PB1494).
      *> §2014:6.2.1 lists none either. Fails if the marked line is
      *> taken in silence as a debugging, comment or source line.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. PB1494D14.
000300 PROCEDURE DIVISION.
000400     DISPLAY "A".
<<    D    DISPLAY "DEBUG".
000600     STOP RUN.
