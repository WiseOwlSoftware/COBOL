      *>--- conformance-case
      *> id: closing-pseudo-text-delimiter-without-a-space
      *> rules: [1985-SR-IV.4.2.1-6]
      *> source-format: fixed
      *> flag: {kind: syntax, at: [85]}
      *> control: closing-pseudo-text-delimiter-without-a-space-control
      *>---
      *> §1985:IV.4.2.1 SR6: "a closing pseudo-text delimiter must be
      *> immediately followed by one of the separators space, comma,
      *> semicolon, or period". The word BY follows it on the marked
      *> line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PSCLOSE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 AAA PIC X(3) VALUE "AAA".
       PROCEDURE DIVISION.
       MAIN-PARA.
<<         REPLACE ==XX1==BY ==AAA==.
           DISPLAY XX1.
           REPLACE OFF.
           STOP RUN.
