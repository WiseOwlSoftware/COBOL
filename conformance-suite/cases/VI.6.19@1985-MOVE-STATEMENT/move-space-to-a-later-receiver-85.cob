      *>--- conformance-case
      *> id: move-space-to-a-later-receiver-85
      *> rules: [1985-GR-VI.6.19.4-2, 1985-GR-VI.6.19.4-3]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the source text shows it"}
      *> control: move-space-to-a-later-receiver-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.19.4 GR2: "The rules referring to identifier-2 also
      *> apply to the other receiving areas." GR3a: "The figurative
      *> constant SPACE, an alphanumeric edited data item, or an
      *> alphabetic data item must not be moved to a numeric or numeric
      *> edited data item." The first receiving item, A, is
      *> alphanumeric; the second, N, is numeric. Fails if the legality
      *> of the move is checked for the first receiving item only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MVSPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(3) VALUE "AAA".
       01  B PIC X(3) VALUE "BBB".
       01  N PIC 9(3) VALUE 7.
       PROCEDURE DIVISION.
       MAIN-P.
<<         MOVE SPACE TO A N.
           DISPLAY "[" A B "]".
           STOP RUN.
