      *>--- conformance-case
      *> id: 2014-GR-B_3_1-T1_57
      *> rules: [2014-GR-B.3.1-T1.57]
      *> accept: [2014]
      *> requires: [2014-A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:B.3.1 Table 1 row 57 (?). An output test: the program
      *> must translate and run at 2014 and DISPLAY exactly the lines
      *> its .out holds, the outcome the rule requires. Placed from
      *> written and run by inventory-2014 r3 by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. R57A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 A0X0123456789٠١٢٣٤٥٦٧٨٩Z PIC X VALUE "Y".
       01 A1X۰۱۲۳۴۵۶۷۸۹०१२३४५६७८९Z PIC X VALUE "Y".
       01 A2X০১২৩৪৫৬৭৮৯੦੧੨੩੪੫੬੭੮੯Z PIC X VALUE "Y".
       01 A3X૦૧૨૩૪૫૬૭૮૯୦୧୨୩୪୫୬୭୮୯Z PIC X VALUE "Y".
       01 A4X௧௨௩௪௫௬௭௮௯౦౧౨౩౪౫౬౭౮౯೦Z PIC X VALUE "Y".
       01 A5X೧೨೩೪೫೬೭೮೯൦൧൨൩൪൫൬൭൮൯๐Z PIC X VALUE "Y".
       01 A6X๑๒๓๔๕๖๗๘๙໐໑໒໓໔໕໖໗໘໙༠Z PIC X VALUE "Y".
       01 A7X༡༢༣༤༥༦༧༨༩၀၁၂၃၄၅၆၇၈၉፩Z PIC X VALUE "Y".
       01 A8X፪፫፬፭፮፯፰፱០១២៣៤៥៦៧៨៩᠐᠑Z PIC X VALUE "Y".
       01 A9X᠒᠓᠔᠕᠖᠗᠘᠙Z PIC X VALUE "Y".
       01 0F0 PIC X VALUE "Y".
       01 L09 PIC X VALUE "Y".
       01 ٠F1 PIC X VALUE "Y".
       01 L1٩ PIC X VALUE "Y".
       01 ۰F2 PIC X VALUE "Y".
       01 L2۹ PIC X VALUE "Y".
       01 ०F3 PIC X VALUE "Y".
       01 L3९ PIC X VALUE "Y".
       01 ০F4 PIC X VALUE "Y".
       01 L4৯ PIC X VALUE "Y".
       01 ੦F5 PIC X VALUE "Y".
       01 L5੯ PIC X VALUE "Y".
       01 ૦F6 PIC X VALUE "Y".
       01 L6૯ PIC X VALUE "Y".
       01 ୦F7 PIC X VALUE "Y".
       01 L7୯ PIC X VALUE "Y".
       01 ௧F8 PIC X VALUE "Y".
       01 L8௯ PIC X VALUE "Y".
       01 ౦F9 PIC X VALUE "Y".
       01 L9౯ PIC X VALUE "Y".
       01 ೦F10 PIC X VALUE "Y".
       01 L10೯ PIC X VALUE "Y".
       01 ൦F11 PIC X VALUE "Y".
       01 L11൯ PIC X VALUE "Y".
       01 ๐F12 PIC X VALUE "Y".
       01 L12๙ PIC X VALUE "Y".
       01 ໐F13 PIC X VALUE "Y".
       01 L13໙ PIC X VALUE "Y".
       01 ༠F14 PIC X VALUE "Y".
       01 L14༩ PIC X VALUE "Y".
       01 ၀F15 PIC X VALUE "Y".
       01 L15၉ PIC X VALUE "Y".
       01 ፩F16 PIC X VALUE "Y".
       01 L16፱ PIC X VALUE "Y".
       01 ០F17 PIC X VALUE "Y".
       01 L17៩ PIC X VALUE "Y".
       01 ᠐F18 PIC X VALUE "Y".
       01 L18᠙ PIC X VALUE "Y".
       PROCEDURE DIVISION.
       P1.
           MOVE "N" TO A0X0123456789٠١٢٣٤٥٦٧٨٩Z
           IF A0X0123456789٠١٢٣٤٥٦٧٨٩Z = "N" AND L18᠙ = "Y"
               DISPLAY "ROW 57 OK"
           END-IF.
           STOP RUN.
