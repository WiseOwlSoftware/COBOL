      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_43
      *> rules: [2014-GR-B.3.1-T1.43]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 43 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R43A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0XᎠᎡᎢᎣᎤᎥᎦᎧᎨᎩᎪᎫᎬᎭᎮᎯᎰᎱᎲᎳZ PIC X VALUE "Y".
       01 A1XᎴᎵᎶᎷᎸᎹᎺᎻᎼᎽᎾᎿᏀᏁᏂᏃᏄᏅᏆᏇZ PIC X VALUE "Y".
       01 A2XᏈᏉᏊᏋᏌᏍᏎᏏᏐᏑᏒᏓᏔᏕᏖᏗᏘᏙᏚᏛZ PIC X VALUE "Y".
       01 A3XᏜᏝᏞᏟᏠᏡᏢᏣᏤᏥᏦᏧᏨᏩᏪᏫᏬᏭᏮᏯZ PIC X VALUE "Y".
       01 A4XᏰᏱᏲᏳᏴZ PIC X VALUE "Y".
       01 ᎠF0 PIC X VALUE "Y".
       01 L0Ᏼ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0XᎠᎡᎢᎣᎤᎥᎦᎧᎨᎩᎪᎫᎬᎭᎮᎯᎰᎱᎲᎳZ
           IF A0XᎠᎡᎢᎣᎤᎥᎦᎧᎨᎩᎪᎫᎬᎭᎮᎯᎰᎱᎲᎳZ = "N" AND L0Ᏼ = "Y"
               DISPLAY "ROW 43 OK"
           END-IF.
           STOP RUN.
