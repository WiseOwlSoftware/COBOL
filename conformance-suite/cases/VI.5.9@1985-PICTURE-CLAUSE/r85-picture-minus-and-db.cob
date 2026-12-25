      *>--- conformance-case
      *> id: r85-picture-minus-and-db
      *> rules: [1985-GR-VI.5.9.4-8]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the PICTURE character-string alone shows it"}
      *> control: r85-picture-minus-and-db-control
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.4 GR8, the editing sign control symbols + - CR DB:
      *> "The symbols are mutually exclusive in any one
      *> character-string". The marked character-string has - and DB,
      *> each at a place where it may stand alone. A compiler that
      *> excludes + and CR or + and - only takes it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85MDB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  W PIC -99DB.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE -5 TO W.
           DISPLAY "[" W "]".
           STOP RUN.
