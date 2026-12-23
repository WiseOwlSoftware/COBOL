      *>--- conformance-case
      *> id: 2014-GR-8_3_1_2_1_3-5
      *> rules: [2014-GR-8.3.1.2.1.3-5]
      *> accept: [2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2014:8.3.1.2.1.3 GR5 (Alphanumeric literals). An output test:
      *> the program must translate and run at 2014 and DISPLAY exactly
      *> the lines its .out holds, the outcome the rule requires. Its
      *> expected outcome rests on the implementor's determination
      *> DOC-A.1-95 (each hexadecimal group maps to the character of
      *> that code), not on the rule alone. Placed from written and run
      *> by inventory-2014 r5 by scripts/spec/place_witnesses.py
      *> (kb/Work PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. S6HEX.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G PIC X(256) VALUE
           X"000102030405060708090A0B0C0D0E0F1011121314151617"
           & X"18191A1B1C1D1E1F"
           & X"202122232425262728292A2B2C2D2E2F3031323334353637"
           & X"38393A3B3C3D3E3F"
           & X"404142434445464748494A4B4C4D4E4F5051525354555657"
           & X"58595A5B5C5D5E5F"
           & X"606162636465666768696A6B6C6D6E6F7071727374757677"
           & X"78797A7B7C7D7E7F"
           & X"808182838485868788898A8B8C8D8E8F9091929394959697"
           & X"98999A9B9C9D9E9F"
           & X"A0A1A2A3A4A5A6A7A8A9AAABACADAEAFB0B1B2B3B4B5B6B7"
           & X"B8B9BABBBCBDBEBF"
           & X"C0C1C2C3C4C5C6C7C8C9CACBCCCDCECFD0D1D2D3D4D5D6D7"
           & X"D8D9DADBDCDDDEDF"
           & X"E0E1E2E3E4E5E6E7E8E9EAEBECEDEEEFF0F1F2F3F4F5F6F7"
           & X"F8F9FAFBFCFDFEFF".
       01 I PIC 9(3).
       01 BAD PIC 9(3) VALUE 0.
       01 BE PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM VARYING I FROM 1 BY 1 UNTIL I > 255
             IF FUNCTION ORD(G(I:1)) NOT = I
               ADD 1 TO BAD
             END-IF
           END-PERFORM
           MOVE BAD TO BE
           DISPLAY "BAD " BE
           IF G(256:1) = HIGH-VALUE DISPLAY "FF HV" END-IF
           STOP RUN.
