      *>--- conformance-case
      *> id: group-usage-bit-over-a-later-inner-item
      *> rules: [SR-13.18.29.3-2, 2014-SR-13.18.29.2-2,
      *>    2002-SR-13.16.27.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: group-usage-bit-over-a-later-inner-item-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.3 SR2 (§2014:13.18.29.2 SR2, §2002:13.16.27.2
      *> SR2): "All elementary items subordinate to the subject of the
      *> entry shall be explicitly or implicitly described as usage
      *> bit, class and category boolean."
      *> A and B are of usage bit; C, the last item, in the group S, is
      *> of usage display. A compiler that checks only the items directly
      *> below G accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUBITIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE BIT.
           05  A PIC 1(2).
           05  S.
               10  B PIC 1.
<<             10  C PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
