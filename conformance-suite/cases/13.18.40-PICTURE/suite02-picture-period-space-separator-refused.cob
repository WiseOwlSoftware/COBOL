      *>--- conformance-case
      *> id: suite02-picture-period-space-separator-refused
      *> rules: [SR-13.18.40.3-7, 2014-SR-8.3.2-8, 2014-SR-13.18.40.2-7,
      *>    SR-8.3.5-8]
      *> flag: {kind: syntax, at: {from: 2014}}
      *> control: suite02-picture-period-separator-control
      *> source-format: fixed
      *>---
      *> The refusal beside
      *> suite02-picture-period-then-space-then-separator. §2014:8.3.2
      *> SR8: "The separator space may optionally immediately precede
      *> all separators except: ... d) The terminating period of a data
      *> description entry that ends with a PICTURE clause that contains
      *> a comma or period as the last character of the picture
      *> character-string." §2014:13.18.40.2 SR7: the clause "shall be
      *> followed immediately (without an intervening separator space)
      *> by the separator period". The marked entry has a space between
      *> the character-string ZZ9. and the separator period, which only
      *> COBOL 2002 allows (§2002:F.2 item 101).
      *> Fails if the marked line is accepted in silence.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S02PSPR.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01 EDITED PIC ZZ9. .
       PROCEDURE DIVISION.
       MAIN.
           MOVE 5 TO EDITED
           DISPLAY "[" EDITED "]"
           STOP RUN.
