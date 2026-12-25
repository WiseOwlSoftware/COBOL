      *>--- conformance-case
      *> id: compute_single_operand_keeps_every_digit
      *> rules: [GR-14.9.8.4-1, 2014-GR-14.9.7.3-1, 2002-GR-14.8.7.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.8.4 GR1 a) (§2014:14.9.7.3 GR1): with native arithmetic,
      *> a single fixed-point literal or data item "evaluates to the exact
      *> algebraic value of that literal or item"; §2002:14.8.7.3 GR1 has
      *> "evaluates to the exact value". Native arithmetic is in effect
      *> here. An item and a literal of 31 digits come through unchanged.
      *> With 13 decimal places, the 5 at the end rounds 012 up to 013 with
      *> ROUNDED, and without it the 9 at the end is cut off.
      *> Fails if the operand goes through a value of fewer digits, such as
      *> binary floating-point (17 digits) or a decimal of 28.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A26CSO.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 B    PIC 9(31) VALUE 1234567890123456789012345678901.
       01 D    PIC 9(31) VALUE 0.
       01 DX   PIC Z(30)9.
       01 F    PIC 9(18)V9(13) VALUE
               123456789012345678.1234567890125.
       01 R    PIC 9(18)V9(12) VALUE 0.
       01 RE   PIC 9(18).9(12).
       PROCEDURE DIVISION.
       M-P.
           COMPUTE D = B
           MOVE D TO DX
           DISPLAY DX
           COMPUTE D = 9876543210987654321098765432109
           MOVE D TO DX
           DISPLAY DX
           COMPUTE R ROUNDED = F
           MOVE R TO RE
           DISPLAY RE
           COMPUTE R = 987654321098765432.1098765432109
           MOVE R TO RE
           DISPLAY RE
           GOBACK.
