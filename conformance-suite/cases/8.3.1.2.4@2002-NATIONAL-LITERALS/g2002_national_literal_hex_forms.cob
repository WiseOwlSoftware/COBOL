      *>--- conformance-case
      *> id: g2002_national_literal_hex_forms
      *> rules: [2002-SR-8.3.1.2.4.2-5, 2002-GR-8.3.1.2.4.3-4,
      *>    2014-SR-8.3.1.2.4.2-5, 2014-SR-8.3.1.2.4.2-4,
      *>    2014-GR-8.5.1-p2]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> NOT PORTABLE: the number of hexadecimal digits that make one
      *>   national character, and the character a bit configuration
      *>   names, are the implementor's (§2002:B.1 items 95 and 29);
      *>   the program assumes four digits of UTF-16.
      *> §2002:8.3.1.2.4.1 - format 2 NX"..." / NX'...' accepted.
      *> §2002:8.3.1.2.4.2 SR5 - each hex-character-sequence-1 has the
      *> implementor's digit count per national character, four
      *> (docs/CONFORMANCE.md DOC-A.1-97): NX"00410042" is two groups,
      *> NX'0043' one; the misgrouped twin is refused.
      *> §2002:8.3.1.2.4.3 GR4 - each group is one national character of
      *> that bit configuration: in the implementor's UTF-16 national
      *> set 0041 0042 are A B and 0043 is C; N3 (from NX) equals N"AB",
      *> N2 (from N"AB") equals NX"00410042", and N4 equals N"C".
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2NAT07.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
           01 N2 PIC N(2) VALUE N"AB".
           01 N3 PIC N(2) VALUE NX"00410042".
           01 N4 PIC N(1) VALUE NX'0043'.
       PROCEDURE DIVISION.
           IF N3 = N"AB" AND N2 = NX"00410042" AND N4 = N"C"
               DISPLAY "NX-EQ"
           ELSE
               DISPLAY "NX-NE"
           END-IF
           STOP RUN.
