      *>--- conformance-case
      *> id: value-signed-literal-of-an-unsigned-variable-85
      *> rules: [1985-SR-VI.5.15.3-2]
      *> flag: {kind: syntax, at: [85],
      *>    why: "the entry is in the text"}
      *> control: value-clauses-that-comply-85
      *> source-format: fixed
      *>---
      *> §1985:VI.5.15.3 SR2: "A signed numeric literal must have
      *> associated with it a signed numeric PICTURE character-string."
      *> The literal +5 of the condition-name has a sign, the PICTURE
      *> character-string of its conditional variable C1 has none. The
      *> value 5 is within the range of C1, so only the sign is wrong.
      *> Fails if the compiler makes the check for the VALUE clause of a
      *> data item only.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1006VS.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC 9(2) VALUE 99.
       01  C1 PIC 9 VALUE 5.
<<         88  C5 VALUE +5.
       01  N PIC 9 VALUE IS 5.
       01  A PIC X(4).
       01  B REDEFINES A.
           05  B1.
               10  B2 PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE "WXYZ" TO A.
           IF C5 DISPLAY "C5".
           IF W = 99 AND N = 5 DISPLAY "W N".
           DISPLAY B2.
           STOP RUN.
