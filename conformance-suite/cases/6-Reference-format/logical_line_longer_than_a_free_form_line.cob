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
      *> conversion." The literal goes over five lines; its logical line
      *> has more than 255 positions.
      *> The literal has 60 A, 180 B and END: positions 238 to 240 are
      *> B, 241 to 243 are END. A logical line cut after 255 positions
      *> loses END.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LONGLOG.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(300).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE
           "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "END" TO X.
           DISPLAY X (238:6).
           STOP RUN.
