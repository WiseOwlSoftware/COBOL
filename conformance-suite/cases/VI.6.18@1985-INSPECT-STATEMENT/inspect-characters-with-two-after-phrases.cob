      *>--- conformance-case
      *> id: inspect-characters-with-two-after-phrases
      *> rules: [1985-SR-VI.6.18.3-4]
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-one-before-or-after-phrase-each-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR4: "No more than one BEFORE phrase and one
      *> AFTER phrase can be specified for any one ALL, LEADING,
      *> CHARACTERS, FIRST, or CONVERTING phrase."
      *> The CHARACTERS phrase has two AFTER phrases.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INSP2C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  X PIC X(6) VALUE "AABCAB".
       01  C1 PIC 9 VALUE 0.
       01  C2 PIC 9 VALUE 0.
       01  C-E PIC X.
       PROCEDURE DIVISION.
       MAIN-PARA.
           INSPECT X TALLYING C1 FOR LEADING "A" BEFORE "B".
<<         INSPECT X TALLYING C2 FOR CHARACTERS AFTER "B" AFTER "C".
           INSPECT X REPLACING FIRST "A" BY "D" BEFORE "B".
           INSPECT X CONVERTING "A" TO "E" AFTER "B".
           INSPECT X CONVERTING "C" TO "F" BEFORE "D".
           MOVE C1 TO C-E.
           DISPLAY "LEADING " C-E.
           MOVE C2 TO C-E.
           DISPLAY "CHARACTERS " C-E.
           DISPLAY X.
           STOP RUN.
