      *>--- conformance-case
      *> id: copy-replacing-invocation-in-ref-modifier-control
      *> rules: [2002-SR-7.1.2.2-9, 2014-SR-7.2.2.2-9]
      *> accept: [2002, 2014]
      *> files: [CPYIDFMT.cpy]
      *> source-format: fixed
      *>---
      *> The control of copy-replacing-invocation-in-ref-modifier: the
      *> identifier in a reference modifier of text-1 is a data-name.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CPINVRMC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G VALUE "abc".
          05 T PIC X OCCURS 3.
       01 S PIC X(5) VALUE "abcde".
       01 I PIC 9 VALUE 1.
       PROCEDURE DIVISION.
       MAIN-P.
<<         COPY CPYIDFMT REPLACING S (I : 1)
               BY S (1 : 1).
           STOP RUN.
