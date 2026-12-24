      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_52
      *> rules: [2014-GR-B.3.1-T1.52]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 52 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R52A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XァアィイゥウェエォオカガキギクグケゲコゴZ PIC X VALUE "Y".
       01 A1XサザシジスズセゼソゾタダチヂッツヅテデトZ PIC X VALUE "Y".
       01 A2XドナニヌネノハバパヒビピフブプヘベペホボZ PIC X VALUE "Y".
       01 A3XポマミムメモャヤュユョヨラリルレロヮワヰZ PIC X VALUE "Y".
       01 A4Xヱヲンヴヵヶヷヸヹヺ・ーZ PIC X VALUE "Y".
       01 ァF0 PIC X VALUE "Y".
       01 L0ヺ PIC X VALUE "Y".
       01 ・F1 PIC X VALUE "Y".
       01 L1・ PIC X VALUE "Y".
       01 ーF2 PIC X VALUE "Y".
       01 L2ー PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XァアィイゥウェエォオカガキギクグケゲコゴZ
           IF A0XァアィイゥウェエォオカガキギクグケゲコゴZ = "N" AND L2ー = "Y"
               DISPLAY "ROW 52 OK"
           END-IF.
           STOP RUN.
