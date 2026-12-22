      *>--- conformance-case
      *> id: SR-8_7_3-p1-preceding
      *> rules: [SR-8.7.3-p1]
      *> source-format: fixed
      *>---
      *> §2023:8.7.3. The concatenation operator is preceded and followed by a space.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P9-S8.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 X PIC X(4).
       PROCEDURE DIVISION.
           MOVE "AB"& "CD" TO X.
           STOP RUN.
