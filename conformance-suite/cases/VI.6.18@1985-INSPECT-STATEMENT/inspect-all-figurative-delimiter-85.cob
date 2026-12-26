      *>--- conformance-case
      *> id: inspect-all-figurative-delimiter-85
      *> rules: [1985-SR-VI.6.18.3-3]
      *> flag: {kind: syntax, at: [85]}
      *> control: inspect-all-figurative-places-85-control
      *> source-format: fixed
      *>---
      *> §1985:VI.6.18.3 SR3: "Each literal must be a nonnumeric
      *> literal and must not be a figurative constant that begins with
      *> the word ALL."
      *> Literal-2, in the AFTER phrase, is one. Fails if
      *> ALL is refused in other places of the statement only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R85IAD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  S PIC X(6) VALUE "AABZAC".
       01  T PIC X(6).
       01  N PIC 9 VALUE 0.
       01  N-E PIC X.
       PROCEDURE DIVISION.
       MAIN-P.
<<         INSPECT S TALLYING N FOR ALL "A" AFTER ALL "Z".
           MOVE N TO N-E.
           DISPLAY N-E.
           MOVE S TO T.
           INSPECT T REPLACING ALL "A" BY "X".
           DISPLAY T.
           MOVE S TO T.
           INSPECT T CONVERTING "A" TO "Q".
           DISPLAY T.
           STOP RUN.
