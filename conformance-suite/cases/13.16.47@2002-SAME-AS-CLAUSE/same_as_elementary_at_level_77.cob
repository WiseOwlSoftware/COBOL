      *>--- conformance-case
      *> id: same_as_elementary_at_level_77
      *> rules: [SR-13.18.49.3-8, 2014-SR-13.18.49.2-8,
      *>    2002-SR-13.16.47.2-8, FMT-13.16.2, 2002-FMT-13.14.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.49.3 SR8: "If the subject of the entry is a level
      *> 77 item, data-name-1 shall reference an elementary item."
      *> The control of g2-same-as-77-group: the same program with the
      *> violation removed (data-name-1 is an elementary item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C075.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WG.
           05 WG1 PIC X.
       77  X SAME AS WG1.
       PROCEDURE DIVISION.
           DISPLAY "OK".
           STOP RUN.
