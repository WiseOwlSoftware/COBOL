      *>--- conformance-case
      *> id: pb1301-strong-elementary-through-type
      *> rules: [SR-13.18.58.3-1, 2014-SR-13.18.58.2-1,
      *>    2002-SR-13.16.56.2-1]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: pb1301-strong-elementary-through-type-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.58.3 SR1: "If the subject of the entry is an
      *> elementary item, the STRONG phrase shall not be specified." T
      *> is elementary because the type E that it names is
      *> (§2023:13.18.57.4 GR1); no PICTURE clause stands in its own
      *> entry. Fails if only a PICTURE clause of the entry makes its
      *> subject elementary.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1301NEL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E TYPEDEF PIC X(3).
<<     01 T TYPEDEF STRONG TYPE E.
       01 V TYPE T.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "DONE"
           STOP RUN.
