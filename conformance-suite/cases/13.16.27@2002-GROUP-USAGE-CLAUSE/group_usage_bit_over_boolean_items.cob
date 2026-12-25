      *>--- conformance-case
      *> id: group_usage_bit_over_boolean_items
      *> rules: [SR-13.18.29.3-2, 2014-SR-13.18.29.2-2,
      *>    2002-SR-13.16.27.2-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.18.29.3 SR2: "When the BIT phrase is specified, USAGE
      *> BIT is implied for the subject of the entry. A USAGE clause
      *> shall not be explicitly specified for the subject of the
      *> entry, but USAGE BIT may be implicitly specified. All
      *> elementary items subordinate to the subject of the entry shall
      *> be explicitly or implicitly described as usage bit, class and
      *> category boolean. All subordinate group items shall be
      *> explicitly or implicitly described as GROUP-USAGE BIT."
      *> The control of g2-gu-ws-bit-nonboolean-sub: the same program
      *> with the violation removed (the elementary item is boolean).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C085.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WREC.
           05 WG GROUP-USAGE BIT.
              10 WA PIC 1(4).
       PROCEDURE DIVISION.
           DISPLAY "ACCEPTED".
           STOP RUN.
