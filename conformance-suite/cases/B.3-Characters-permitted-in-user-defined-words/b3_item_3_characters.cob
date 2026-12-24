*>--- conformance-case
*> id: b3_item_3_characters
*> rules: [SR-B.3-3, SR-B.3-p255, SR-B.3-p256, SR-B.1-p1]
*> accept: {from: 2023}
*> requires: [A.4.6]
*> source-format: free
*>---
      *> A character of Annex B is an extended letter "if it exists in the implementor-defined compile-time
      *>   coded character set" (§2023:8.1.3.2 GR4a): the optional element of A.4.6, named in requires.
      *> §2023:B.3 item 3: its characters are permitted neither first nor last. Each line names one row of the
      *>   list. Its data-names hold every character of a row of at most 400, and the first two, the
      *>   middle and the last two of each range of a longer row, in the outermost places the item allows.
      *> Fails if the hyphen, the underscore or U+30FB is refused, or taken for an operator or a separator,
      *>   between two characters of a word: the data-name of its row is then no word.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. B3ITEM3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 a-b_w1 PIC X VALUE "N".
       01 a・w2 PIC X VALUE "N".
       PROCEDURE DIVISION.
       MAIN-PARAGRAPH.
           MOVE "Y" TO a-b_w1.
           IF a-b_w1 = "Y"
              DISPLAY "Basic special characters" END-IF.
           MOVE "Y" TO a・w2.
           IF a・w2 = "Y"
              DISPLAY "Additional medial character" END-IF.
           STOP RUN.
