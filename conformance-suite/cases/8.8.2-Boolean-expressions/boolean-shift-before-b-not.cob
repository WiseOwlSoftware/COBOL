      *>--- conformance-case
      *> id: boolean-shift-before-b-not
      *> rules: [SR-8.8.2-6]
      *> flag: {kind: syntax, at: {from: 2023}}
      *> control: boolean_shift_operands_control
      *> source-format: fixed
      *>---
      *> §2023:8.8.2 SR6: in the table of the combinations of symbols
      *> in boolean expressions, a boolean shift operator is followed
      *> by an identifier or a literal alone. In the marked expression
      *> B-NOT follows it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. A1SHNT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  P PIC 1(4) VALUE B"1100".
       01  R PIC 1(4).
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
<<         COMPUTE R = P B-SHIFT-L B-NOT P
           MOVE R TO X
           DISPLAY X
           COMPUTE R = P B-SHIFT-R 2
           MOVE R TO X
           DISPLAY X
           COMPUTE R = B"0110" B-SHIFT-L 2
           MOVE R TO X
           DISPLAY X
           COMPUTE R = P B-SHIFT-R 1 END-COMPUTE
           MOVE R TO X
           DISPLAY X
           STOP RUN.
