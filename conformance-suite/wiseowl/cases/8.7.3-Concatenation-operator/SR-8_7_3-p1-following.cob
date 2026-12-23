      *>--- conformance-case
      *> id: SR-8_7_3-p1-following
      *> rules: [SR-8.7.3-p1]
      *> source-format: fixed
      *>---
      *> §2023:8.7.3. The concatenation operator is preceded and followed by a space.
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. CONCAT1-S8.
000300 PROCEDURE DIVISION.
000400     DISPLAY "AB" &"CD".
000500     STOP RUN.
