      *>--- conformance-case
      *> id: g2-gu-ws-bit-nonboolean-sub
      *> rules: [SR-13.18.29.3-2, 2014-SR-13.18.29.2-2,
      *>    2002-SR-13.16.27.2-2]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: group_usage_bit_over_boolean_items
      *> source-format: fixed
      *>---
      *> §2002:13.16.27.2 SR2 - every elementary item subordinate to a
      *> GROUP-USAGE BIT subject shall be usage bit, class and category
      *> boolean: WA PIC X(4) under WG in working-storage. Accepting it fails.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2GU06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WREC.
           05 WG GROUP-USAGE BIT.
<<            10 WA PIC 1(4) USAGE DISPLAY.
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
