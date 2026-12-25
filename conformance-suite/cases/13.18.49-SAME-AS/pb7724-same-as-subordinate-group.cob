*>--- conformance-case
*> id: pb7724-same-as-subordinate-group
*> rules: [SR-13.18.49.3-7, 2014-SR-13.18.49.2-7,
*>    2002-SR-13.16.47.2-7]
*> flag: {kind: syntax, at: {from: 2002}}
*> control: same_as_an_elementary_item_of_a_group
*> source-format: free
*>---
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7724SG.
      *> 13.18.49.3 SR7 (2002 13.16.47.2 SR7, 2014 13.18.49.2 SR7): "Data-name-1 shall
      *> reference an elementary item or a level 1 group item".  H is a level 5 group.
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 H.
             10 L PIC X(3).
       01 Y SAME AS H. *> <<
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
