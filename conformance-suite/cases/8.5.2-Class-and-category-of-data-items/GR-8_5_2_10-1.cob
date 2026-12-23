      *>--- conformance-case
      *> id: GR-8_5_2_10-1
      *> rules: [GR-8.5.2.10-1, GR-8.5.2.1-p4, 2014-GR-8.5.2.8-1,
      *>    GR-8.5.2.10-p2, GR-8.5.2.1-p1]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.10 GR1 (Class and category of data items and
      *> literals). An output test: the program must translate and run
      *> at 2023 and DISPLAY exactly the lines its .out holds, the
      *> outcome the rule requires. Placed from written and run by the
      *> 2023 hand audit of the WEAK drafts (checked against the 2023
      *> text, §2023:14.9.11.4 GR1) by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
      *> Corrected by hand: DISPLAY of the numeric LENGTH function
      *> result is implementor-defined in form; route it through an
      *> unsigned PIC 9 item. LENGTH of PIC N(4) is 4 national
      *> positions; MOVE pads with national spaces. (§2023:14.9.11.4
      *> GR1)
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NATPIC2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-NAT PIC N(4) VALUE N"WXYZ".
       01 WS-LEN PIC 9.
       01  WS-LEN-E PIC X.
       PROCEDURE DIVISION.
           MOVE FUNCTION LENGTH(WS-NAT) TO WS-LEN
           MOVE WS-LEN TO WS-LEN-E
           DISPLAY WS-LEN-E
           MOVE N"AB" TO WS-NAT
           IF WS-NAT = N"AB  "
               DISPLAY "NATIONAL PADDED"
           ELSE
               DISPLAY "NOT PADDED"
           END-IF
           STOP RUN.
