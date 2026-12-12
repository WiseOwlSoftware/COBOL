      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: g2002-hex-national-literal-zero-length
      *> rules: [2002-FMT-8.3.1.2.4.1, 2002-SR-8.3.1.2.4.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.4.1 writes the content of every national literal
      *> in
      *> braces, one or more occurrences, and §2002:8.3.1.2.4.2 SR1
      *> requires
      *> its length to "be greater than zero": NX'' is not a COBOL-2002
      *> national literal and the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT03.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 N1 PIC N(2).
       PROCEDURE DIVISION.
           MOVE NX'' TO N1
           STOP RUN.
      *>--- test
      *> id: g2002-national-literal-zero-length
      *> rules: [2002-FMT-8.3.1.2.4.1, 2002-SR-8.3.1.2.4.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.4.1 writes the content of every national literal
      *> in
      *> braces, one or more occurrences, and §2002:8.3.1.2.4.2 SR1
      *> requires
      *> its length to "be greater than zero": N"" is not a COBOL-2002
      *> national literal and the program is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT02.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 N1 PIC N(2).
       PROCEDURE DIVISION.
           MOVE N"" TO N1
           STOP RUN.
      *>--- test
      *> id: g2002_national_literal_forms
      *> rules: [2002-FMT-8.3.1.2.4.1, 2002-SR-8.3.1.2.4.2-1, 2002-SR-8.3.1.2.4.2-5, 2002-GR-8.3.1.2.4.3-4]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.4.1 - format 1 N"..." / N'...' and format 2
      *> NX"..." / NX'...', each with one or more characters, accepted.
      *> §2002:8.3.1.2.4.2 SR1 - "greater than zero and less than or
      *> equal
      *> to 160 national character positions": N"AB" (2) and the
      *> 160-position
      *> literal continued with the floating indicator "- (§2002:6.1.2)
      *> are
      *> accepted; the zero-length and 161-position twins are refused.
      *> §2002:8.3.1.2.4.2 SR3 - N'XY''' holds one apostrophe: XY'.
      *> §2002:8.3.1.2.4.2 SR5 - each hex-character-sequence-1 has the
      *> implementor's digit count per national character, four
      *> (docs/CONFORMANCE.md DOC-A.1-97): NX"00410042" is two groups,
      *> NX'0043' one; the misgrouped twin is refused.
      *> §2002:8.3.1.2.4.3 GR4 - each group is one national character of
      *> that bit configuration: in the implementor's UTF-16 national
      *> set
      *> 0041 0042 are A B and 0043 is C; N3 (from NX) equals N"AB" and
      *> N2 (from N"AB") equals NX"00410042" (line 3).
      *> EXPECTED, DERIVED: 1[XY'][AB] 2[AB][C] 3[NX-EQ] 4[AB][B]
      *> 5[160].
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT06.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 N1 PIC N(3) VALUE N'XY'''.
           01 N2 PIC N(2) VALUE N"AB".
           01 N3 PIC N(2) VALUE NX"00410042".
           01 N4 PIC N(1) VALUE NX'0043'.
           01 N160 PIC N(160).
           01 L3 PIC 999.
       PROCEDURE DIVISION.
           DISPLAY "1[" N1 "][" N2 "]"
           DISPLAY "2[" N3 "][" N4 "]"
           IF N3 = N"AB" AND N2 = NX"00410042"
               DISPLAY "3[NX-EQ]"
           ELSE
               DISPLAY "3[NX-NE]"
           END-IF
           MOVE N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"-
           "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBB"-
           "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB"-
           "BBBBBBBBBB"
               TO N160
           DISPLAY "4[" N160(80:2) "][" N160(160:1) "]"
           MOVE FUNCTION LENGTH(N160) TO L3
           DISPLAY "5[" L3 "]"
           GOBACK.
       END PROGRAM G2NAT06.
      *>--- test
      *> id: g2002_national_literal_separators
      *> rules: [2002-GR-8.3.1.2.4.3-1]
      *> accept: [2002]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.4.3 GR1 - "The separators that delimit the
      *> national literal are not included in the value of the national
      *> literal."
      *> Both formats and both delimiters: N"AB", N'AB' and NX"00410042"
      *> (four hex digits per national character, DOC-A.1-97/98) each
      *> have the two-character value AB, so LENGTH (§2002:15.39.3 RV2,
      *> national character positions) is 2 and a MOVE to N(4) gives AB
      *> and two spaces. N"A""B" (§2002:8.3.1.2.4.2 SR3: the doubled
      *> quotation symbol is one quotation symbol) has the value A"B,
      *> length 3.
      *> WHY EACH LEG CAN FAIL: a delimiter kept in the value shows a
      *> quote or N in QD/AP/HX/DQ, a length above 2 in LQ/LA/LHX or
      *> above 3 in LDQ, and EQ=N when the three spellings do not decode
      *> to one value.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W-N4  PIC N(4).
       01 W-V   PIC N(4) VALUE N'AB'.
       01 W-Q   PIC N(3).
       01 W-H   PIC N(4).
       01 W-L   PIC 99.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"AB" TO W-N4.
           DISPLAY "QD=[" W-N4 "]".
           DISPLAY "AP=[" W-V "]".
           MOVE FUNCTION LENGTH(N"AB") TO W-L.
           DISPLAY "LQ=" W-L.
           MOVE FUNCTION LENGTH(N'AB') TO W-L.
           DISPLAY "LA=" W-L.
           MOVE N"A""B" TO W-Q.
           DISPLAY "DQ=[" W-Q "]".
           MOVE FUNCTION LENGTH(N"A""B") TO W-L.
           DISPLAY "LDQ=" W-L.
           MOVE NX"00410042" TO W-H.
           DISPLAY "HX=[" W-H "]".
           MOVE FUNCTION LENGTH(NX"00410042") TO W-L.
           DISPLAY "LHX=" W-L.
           MOVE N"AB" TO W-N4.
           IF W-N4 = N'AB' AND W-N4 = NX"00410042"
              DISPLAY "EQ=Y"
           ELSE
              DISPLAY "EQ=N"
           END-IF.
           GOBACK.
       END PROGRAM G2NAT01.
      *>--- test
      *> id: g2002-national-literal-161-positions
      *> rules: [2002-SR-8.3.1.2.4.2-1]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.4.2 SR1 - at most 160 national character
      *> positions.
      *> The literal below, continued with the floating indicator, holds
      *> 161 (80 A, 81 B) and is refused. Its 160 twin is
      *> g2002_national_literal_forms.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 N1 PIC N(161).
       PROCEDURE DIVISION.
           MOVE N"AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA"-
           "AAAAAAAAAAAAAAAAAAAAAAAAAAAAAABBBBBBBBBBBBBBBBBBBB"-
           "BBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBBB"-
           "BBBBBBBBBBB"
               TO N1
           STOP RUN.
      *>--- test
      *> id: g2002-hex-national-literal-misgrouped
      *> rules: [2002-SR-8.3.1.2.4.2-5]
      *> portable: unverified
      *>---
      *> §2002:8.3.1.2.4.2 SR5 - "Each hex-character-sequence-1 shall
      *> consist of the number of hexadecimal digits that the
      *> implementor
      *> has specified as the number of hexadecimal digits that map to a
      *> national character": four here (docs/CONFORMANCE.md
      *> DOC-A.1-97),
      *> so NX"004" (three digits) violates SR5 and is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT05.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 N1 PIC N(2).
       PROCEDURE DIVISION.
           MOVE NX"004" TO N1
           STOP RUN.
