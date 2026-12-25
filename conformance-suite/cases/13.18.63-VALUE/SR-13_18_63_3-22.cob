      *>--- conformance-case
      *> id: SR-13_18_63_3-22
      *> rules: [SR-13.18.63.3-22, 2014-GR-13.18.63.3-14,
      *>    GR-8.5.1.9.1-p3, 2014-GR-8.5.1.6.3-p3]
      *> accept: {from: 2014}
      *> requires: [A.4.4]
      *> source-format: fixed
      *>---
      *> §2023:13.18.63.3 SR22 (VALUE clause). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from written and run by the 2023 hand audit of the WEAK drafts
      *> (checked against the 2023 text, §2023:13.18.63.4 GR14) by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: SR22 is a Format 2 (table) VALUE rule; the
      *> draft used a Format 1 VALUE and so did not exercise it. Use a
      *> Format 2 VALUE without TO under an OCCURS DYNAMIC that has TO
      *> 5: literals repeat X Y X Y X up to the expected capacity (GR16b
      *> sets initial capacity 5). (§2023:13.18.63.4 GR14)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DYNVAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-TAB.
           05  WS-EL OCCURS DYNAMIC CAPACITY IN WS-CAP
                     FROM 2 TO 5 INITIALIZED.
               10  WS-CH PIC X VALUES ARE "X" "Y" FROM (1).
       PROCEDURE DIVISION.
           DISPLAY WS-CH (1) WS-CH (2) WS-CH (3)
           STOP RUN.
