      *>--- conformance-case
      *> id: logical_line_longer_than_a_free_form_line
      *> rules: [GR-6.1-2, 2014-GR-6.1-2, GR-6.5-p1, 2014-GR-6.5-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:6.1 item 2 b) (§2014:6.1): after logical conversion
      *> "lines may be longer" than the 255 positions of a free-form
      *> line. §2023:6.5: "There is no restriction on the maximum line
      *> length of the free-format text resulting from logical
      *> conversion." The literal goes over six lines; its logical line
      *> has 315 positions: 4 spaces, the quotation mark, 60 A, 180 B,
      *> 60 C, END, and the 7 of the end of the statement. Positions
      *> 298 to 300 of the literal are C, 301 to 303 are END. A logical
      *> line cut after 255 positions loses END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LONGLOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(400).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE
           "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "CCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCCC
      -    "END" TO X.
           DISPLAY X (298:6).
           STOP RUN.
