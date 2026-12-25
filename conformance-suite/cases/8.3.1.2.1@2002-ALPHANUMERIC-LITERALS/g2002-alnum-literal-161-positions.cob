      *>--- conformance-case
      *> id: g2002-alnum-literal-161-positions
      *> rules: [2002-SR-8.3.1.2.1.2-1, 1985-SR-IV.4.2.2.2.1-p1]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85, 2002]}
      *> control: g2002-alnum-literal-161-positions-control
      *>---
      *> At 85: §1985:IV.4.2.2.2.1 p1 has the implementor "allow for
      *> nonnumeric literals of 1 through 160 characters in length", and
      *> §1985:B.2.1 item 6 reads it as a limit of the language: "A
      *> nonnumeric literal has an upper limit of 160 characters in
      *> length." A longer one is an extension.
      *> §2002:8.3.1.2.1.2 SR1 - the length "shall be greater than zero
      *> and less than or equal to 160 alphanumeric character
      *> positions".
      *> The continued literal below holds 161 positions (80 A, 81 B),
      *> one past the 2002 bound, and is refused. Its 160-position twin is
      *> g2002_alnum_literal_forms.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2ALN05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC X(161).
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         MOVE "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA
      -    "AAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB
      -    "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB"
               TO W
           STOP RUN.
