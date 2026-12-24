      *>--- conformance-case
      *> id: suite14_boolean_symbol_pairs_control
      *> rules: [2002-SR-8.8.2-5, 2014-SR-8.8.2-5, SR-8.8.2-6]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> Control of the suite14-boolean-pair tests. Each pair of
      *> adjacent symbols in the two expressions is one that the table
      *> of §2014:8.8.2 SR5 (§2002:8.8.2 SR5, §2023:8.8.2 SR6) marks as
      *> permissible.
      *> 1100 B-AND 1010 is 1000, B-OR 0001 is 1001. B-NOT (1010 B-OR
      *> 0001) is 0100, B-AND 1100 is 0100.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. WDE869A1.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC 1(4) VALUE B"1100".
       01  B PIC 1(4) VALUE B"1010".
       01  C PIC 1(4) VALUE B"0001".
       01  R PIC 1(4).
       01  X PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           COMPUTE R = (A B-AND B) B-OR C
           MOVE R TO X
           DISPLAY X
           COMPUTE R = B-NOT (B B-OR C) B-AND A
           MOVE R TO X
           DISPLAY X
           STOP RUN.
