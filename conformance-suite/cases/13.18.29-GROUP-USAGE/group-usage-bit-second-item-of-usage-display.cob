      *>--- conformance-case
      *> id: group-usage-bit-second-item-of-usage-display
      *> rules: [SR-13.18.29.3-2, 2014-SR-13.18.29.2-2,
      *>    2002-SR-13.16.27.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: group_usage_bit_over_two_bit_items
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.3 SR2 (§2014:13.18.29.2 SR2, §2002:13.16.27.2
      *> SR2): "All elementary items subordinate to the subject of the
      *> entry shall be explicitly or implicitly described as usage
      *> bit, class and category boolean."
      *> The first item, A, is implicitly of usage bit. The second, B,
      *> has usage display. A compiler that checks only the first item
      *> of the group accepts it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUBIT2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G GROUP-USAGE BIT.
           05  A PIC 1(4).
<<         05  B PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "OK"
           STOP RUN.
