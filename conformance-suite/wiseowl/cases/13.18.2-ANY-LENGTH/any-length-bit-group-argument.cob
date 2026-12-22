      *>--- conformance-case
      *> id: any-length-bit-group-argument
      *> rules: [GR-13.18.2.4-1, 2014-FMT-13.16.1, 2014-GR-13.18.2.3-1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.2.4 GR1 (§2002:13.16.2.3 GR1): an ANY LENGTH
      *> formal is "a zero-length item when the corresponding argument
      *> ... is a zero-length item", otherwise "n repetitions of the
      *> picture symbol ... where n is the length of the corresponding
      *> argument". A bit group "is treated as though it were an
      *> elementary data item of usage bit and class and category
      *> boolean described with PICTURE 1(m), where m is the bit length
      *> of the group" (§2023:13.18.29.4 GR1b), and its length is in
      *> boolean positions (§2023:15.50.4 RV1), so a PIC 1 ANY LENGTH
      *> USAGE BIT formal has m positions, and BY REFERENCE it is the
      *> group's bits (§2023:14.2.3 GR8). For an occurs-depending bit
      *> group §2023:14.8.2.2 gives the maximum length BY REFERENCE and
      *> the current one BY CONTENT.
      *>   - G (2 x 8 bits): LEN=16 both ways, the bits as stored;
      *>   - a store of 16 bits through the BY REFERENCE formal is G's;
      *>   - D (3 x 4 bits, N = 2): BY CONTENT 8, BY REFERENCE 12;
      *>   - D with N = 0 BY CONTENT: the zero-length item, LEN= 0.
      *> A formal that took the group's storage characters would have
      *> length 2 (G) or 1 (D), and the comparisons would fail. WiseOwl's
      *> own: the formal shares the group's bits, whose packing is the
      *> implementor's (docs/CONFORMANCE.md D-USAGE-BIT).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALBGMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 G GROUP-USAGE BIT.
          05 C PIC 1(8) OCCURS 2.
       01 N PIC 9 VALUE 3.
       01 D GROUP-USAGE BIT.
          05 DC PIC 1(4) OCCURS 0 TO 3 TIMES DEPENDING ON N.
       PROCEDURE DIVISION.
           MOVE B"10100101" TO C(1)
           MOVE B"11110000" TO C(2)
           MOVE B"1001" TO DC(1)
           MOVE B"0110" TO DC(2)
           MOVE B"1111" TO DC(3)
           CALL "ALBGSUB" USING BY REFERENCE G
           CALL "ALBGSUB" USING BY CONTENT G
           CALL "ALBGSET" USING G
           IF C(1) = B"00001111" AND C(2) = B"00110011"
              DISPLAY "STORE OK"
           ELSE
              DISPLAY "STORE BAD"
           END-IF
           MOVE 2 TO N
           CALL "ALBGSUB" USING BY CONTENT D
           CALL "ALBGSUB" USING BY REFERENCE D
           MOVE 0 TO N
           CALL "ALBGSUB" USING BY CONTENT D
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALBGSUB.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 E PIC Z9.
       LINKAGE SECTION.
       01 P PIC 1 ANY LENGTH USAGE BIT.
       PROCEDURE DIVISION USING P.
           MOVE FUNCTION LENGTH(P) TO E
           EVALUATE TRUE
              WHEN FUNCTION LENGTH(P) = 0
                 DISPLAY "LEN=" E
              WHEN P = B"1010010111110000"
                 DISPLAY "LEN=" E " G"
              WHEN P = B"10010110"
                 DISPLAY "LEN=" E " D CURRENT"
              WHEN P = B"100101101111"
                 DISPLAY "LEN=" E " D MAXIMUM"
              WHEN OTHER
                 DISPLAY "LEN=" E " BAD"
           END-EVALUATE
           GOBACK.
       END PROGRAM ALBGSUB.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ALBGSET.
       DATA DIVISION.
       LINKAGE SECTION.
       01 P PIC 1 ANY LENGTH USAGE BIT.
       PROCEDURE DIVISION USING P.
           MOVE B"0000111100110011" TO P
           GOBACK.
       END PROGRAM ALBGSET.
       END PROGRAM ALBGMAIN.
