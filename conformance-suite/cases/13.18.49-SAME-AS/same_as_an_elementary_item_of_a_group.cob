*>--- conformance-case
*> id: same_as_an_elementary_item_of_a_group
*> rules: [SR-13.18.49.3-7, 2014-SR-13.18.49.2-7,
*>    2002-SR-13.16.47.2-7]
*> accept: {from: 2002}
*> source-format: free
*>---
*> §2023:13.18.49.3 SR7: "Data-name-1 shall reference an
*> elementary item or a level 1 group item described in the file,
*> working-storage, local-storage, or linkage section."
*> The control of pb7724-same-as-subordinate-group: the same
*> program with the violation removed (data-name-1 is an
*> elementary item).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. C5C073.
      *> 13.18.49.3 SR7 (2002 13.16.47.2 SR7, 2014 13.18.49.2 SR7): "Data-name-1 shall
      *> reference an elementary item or a level 1 group item".  H is a level 5 group.
      *> The refusal cites the rule of the edition in force (kb/Work PB7724).
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G.
          05 H.
             10 L PIC X(3).
       01 Y SAME AS L.
       PROCEDURE DIVISION.
       MAIN.
           STOP RUN.
