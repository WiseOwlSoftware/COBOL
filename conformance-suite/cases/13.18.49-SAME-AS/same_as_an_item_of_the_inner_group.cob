      *>--- conformance-case
      *> id: same_as_an_item_of_the_inner_group
      *> rules: [2002-SR-13.16.47.2-3, 2014-SR-13.18.49.2-3,
      *>    SR-13.18.49.3-3]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> The control of
      *> same-as-the-group-two-levels-above:
      *> data-name-1 is the elementary item X.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SAMETWOC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G.
           05  H.
               10  X PIC X.
               10  A SAME AS X.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
