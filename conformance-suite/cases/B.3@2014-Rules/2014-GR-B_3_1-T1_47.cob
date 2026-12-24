      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_47
      *> rules: [2014-GR-B.3.1-T1.47]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 47 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R47A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XកខគឃងចឆជឈញដឋឌឍណតថទធនZ PIC X VALUE "Y".
       01 A1XបផពភមយរលវឝឞសហឡអឣឤឥឦឧZ PIC X VALUE "Y".
       01 A2XឨឩឪឫឬឭឮឯឰឱឲឳZ PIC X VALUE "Y".
       01 កF0 PIC X VALUE "Y".
       01 L0ឳ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XកខគឃងចឆជឈញដឋឌឍណតថទធនZ
           IF A0XកខគឃងចឆជឈញដឋឌឍណតថទធនZ = "N" AND L0ឳ = "Y"
               DISPLAY "ROW 47 OK"
           END-IF.
           STOP RUN.
