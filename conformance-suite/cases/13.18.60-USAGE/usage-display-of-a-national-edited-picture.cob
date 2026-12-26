      *>--- conformance-case
      *> id: usage-display-of-a-national-edited-picture
      *> rules: [2002-SR-13.16.58.2-19, 2014-SR-13.18.60.2-20,
      *>    SR-13.18.60.3-20]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: usage-display-of-a-national-edited-picture-control
      *> source-format: fixed
      *>---
      *> §2023:13.18.60.3 SR20 (§2014:13.18.60.2 SR20, §2002:13.16.58.2
      *> SR19): "Only the NATIONAL phrase may be specified in a USAGE
      *> clause associated with an elementary data item whose explicit
      *> or implicit picture character-string contains the symbol 'N'."
      *> The picture character-string contains N beside the symbol /,
      *> so the item is national-edited. Fails if a compiler applies
      *> the rule only to items of category national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1310NE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
<<     01  X PIC NN/NN USAGE DISPLAY.
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"ABCD" TO X.
           IF X = N"AB/CD"
               DISPLAY "EDITED"
           ELSE
               DISPLAY "NOT EDITED"
           END-IF.
           STOP RUN.
