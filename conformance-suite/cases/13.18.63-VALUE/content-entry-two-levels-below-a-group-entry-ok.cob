      *>--- conformance-case
      *> id: content-entry-two-levels-below-a-group-entry-ok
      *> rules: [SR-13.18.63.3-36]
      *> accept: {from: 2002}
      *> requires: [A.4.14]
      *> source-format: fixed
      *>---
      *> The control of content-entry-two-levels-below-a-group-entry: the
      *> same program without the entry of G. Neither X nor Z is
      *> subordinate to an item with an entry, so both entries are legal.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CEVG2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  R.
           05  G.
               10  H.
                   15  X PIC X(2) VALUE "CD".
<<                     88  X-BAD VALUES "AB" "BA" ARE INVALID.
                   15  Y PIC X(2) VALUE "EF".
           05  Z PIC X(2) VALUE "GH".
               88  VALUE "HG" IS INVALID.
       PROCEDURE DIVISION.
       MAIN-P.
           IF X-BAD
               DISPLAY "BAD"
           ELSE
               DISPLAY X "/" Y "/" Z
           END-IF
           STOP RUN.
