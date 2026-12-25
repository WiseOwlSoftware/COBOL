      *>--- conformance-case
      *> id: inspect-one-before-or-after-phrase-each-control
      *> rules: [1985-SR-VI.6.18.3-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of inspect-leading-with-two-before-phrases,
      *> inspect-characters-with-two-after-phrases,
      *> inspect-first-with-two-before-phrases,
      *> r85-inspect-converting-after-twice and
      *> r85-inspect-converting-before-twice: the same program without
      *> the violation.
      *> AABCAB has two leading As before the first B and three
      *> characters after it. The first A becomes D, the A after the
      *> first B becomes E, and no C stands before D, so the C is kept.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP2K.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(6) VALUE "AABCAB".
       01  C1 PIC 9 VALUE 0.
       01  C2 PIC 9 VALUE 0.
       01  C-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X TALLYING C1 FOR LEADING "A" BEFORE "B".
           INSPECT X TALLYING C2 FOR CHARACTERS AFTER "B".
           INSPECT X REPLACING FIRST "A" BY "D" BEFORE "B".
           INSPECT X CONVERTING "A" TO "E" AFTER "B".
           INSPECT X CONVERTING "C" TO "F" BEFORE "D".
           MOVE C1 TO C-E.
           DISPLAY "LEADING " C-E.
           MOVE C2 TO C-E.
           DISPLAY "CHARACTERS " C-E.
           DISPLAY X.
           STOP RUN.
