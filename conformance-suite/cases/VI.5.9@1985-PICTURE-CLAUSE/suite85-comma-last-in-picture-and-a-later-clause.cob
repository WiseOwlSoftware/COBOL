      *>--- conformance-case
      *> id: suite85-comma-last-in-picture-and-a-later-clause
      *> rules: [1985-GR-VI.5.9.5-4, 2002-SR-13.16.38.2-8]
      *> flag: {kind: syntax, at: [85, 2002], why: "a clause after the
      *>    PICTURE clause is visible in the source text"}
      *> control: 1985-GR-VI_5_9_5-4
      *> source-format: fixed
      *>---
      *> §1985:VI.5.9.5 GR4: "If the insertion character ','
      *> (comma) is the last symbol in the PICTURE
      *> character-string, the PICTURE clause must be the last
      *> clause of the data description entry and must be
      *> immediately followed by the separator period."
      *>
      *> In the marked line the first comma is the last symbol of
      *> the character-string and the second one is the separator
      *> comma, after which another clause follows. (One comma and
      *> a space would be the separator alone.)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S85CLP.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  E PIC 999,, BLANK WHEN ZERO.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE 5 TO E.
           DISPLAY E.
           STOP RUN.
