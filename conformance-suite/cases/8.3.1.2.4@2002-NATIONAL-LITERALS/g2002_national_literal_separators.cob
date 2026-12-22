      *>--- conformance-case
      *> id: g2002_national_literal_separators
      *> rules: [2002-GR-8.3.1.2.4.3-1, 2014-GR-8.3.1.2.4.3-1]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> §2002:8.3.1.2.4.3 GR1 - "The separators that delimit the
      *> national literal are not included in the value of the national
      *> literal."
      *> Both delimiters: N"AB" and N'AB' each have the two-character
      *> value AB, so LENGTH (§2002:15.39.3 RV2,
      *> national character positions) is 2 and a MOVE to N(4) gives AB
      *> and two spaces. N"A""B" (§2002:8.3.1.2.4.2 SR3: the doubled
      *> quotation symbol is one quotation symbol) has the value A"B,
      *> length 3. The national values are compared, not shown (their
      *> device form is the implementor's). The hexadecimal format NX is
      *> not used: how many digits make a national character is the
      *> implementor's (§2002:B.1 item 95).
      *> WHY EACH LEG CAN FAIL: a delimiter kept in the value makes
      *> QD/AP/DQ NE, a length above 2 in LQ/LA or above 3 in LDQ, and
      *> EQ=N when the two spellings do not decode to one value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N4  PIC N(4).
       01 W-V   PIC N(4) VALUE N'AB'.
       01 W-Q   PIC N(3).
       01 W-L   PIC 99.
       01 W-LX REDEFINES W-L PIC XX.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"AB" TO W-N4.
           IF W-N4 = N"AB  " DISPLAY "QD=EQ" ELSE DISPLAY "QD=NE"
           END-IF.
           IF W-V = N"AB  " DISPLAY "AP=EQ" ELSE DISPLAY "AP=NE"
           END-IF.
           MOVE FUNCTION LENGTH(N"AB") TO W-L.
           DISPLAY "LQ=" W-LX.
           MOVE FUNCTION LENGTH(N'AB') TO W-L.
           DISPLAY "LA=" W-LX.
           MOVE N"A""B" TO W-Q.
           IF W-Q = N"A""B" DISPLAY "DQ=EQ" ELSE DISPLAY "DQ=NE"
           END-IF.
           MOVE FUNCTION LENGTH(N"A""B") TO W-L.
           DISPLAY "LDQ=" W-LX.
           MOVE N"AB" TO W-N4.
           IF W-N4 = N'AB'
              DISPLAY "EQ=Y"
           ELSE
              DISPLAY "EQ=N"
           END-IF.
           STOP RUN.
