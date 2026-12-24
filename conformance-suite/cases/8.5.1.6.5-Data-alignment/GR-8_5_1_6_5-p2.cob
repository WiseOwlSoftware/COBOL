      *>--- conformance-case
      *> id: GR-8_5_1_6_5-p2
      *> rules: [GR-8.5.1.6.5-p2]
      *> accept: {from: 2023}
      *> requires: [A.3-15]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:8.5.1.6.5. Boolean, pointer, object and national items
      *> each measured against a following item. An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRAL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NT TYPEDEF STRONG.
          05 NB PIC 1(8) USAGE BIT.
          05 TX PIC X.
          05 TB PIC S9(4) USAGE BINARY SYNCHRONIZED.
       01 PT TYPEDEF STRONG.
          05 PP USAGE POINTER.
          05 PX PIC X.
       01 OT TYPEDEF STRONG.
          05 OO USAGE OBJECT REFERENCE.
          05 OX PIC X.
       01 GT TYPEDEF STRONG.
          05 GN PIC N(2).
          05 GX PIC X.
       01 A TYPE NT.
       01 B TYPE NT.
       01 P TYPE PT.
       01 O TYPE OT.
       01 G TYPE GT.
       PROCEDURE DIVISION.
           IF FUNCTION BYTE-LENGTH(A) = FUNCTION BYTE-LENGTH(NB OF A)
              + 1 + FUNCTION BYTE-LENGTH(TB OF A)
              DISPLAY "BIT-FIRST" ELSE DISPLAY "BIT-SLACK".
           IF FUNCTION BYTE-LENGTH(P)
              = FUNCTION BYTE-LENGTH(PP OF P) + 1
              DISPLAY "PTR-FIRST" ELSE DISPLAY "PTR-SLACK".
           IF FUNCTION BYTE-LENGTH(O)
              = FUNCTION BYTE-LENGTH(OO OF O) + 1
              DISPLAY "OBJ-FIRST" ELSE DISPLAY "OBJ-SLACK".
           IF FUNCTION BYTE-LENGTH(G)
              = FUNCTION BYTE-LENGTH(GN OF G) + 1
              DISPLAY "NAT-FIRST" ELSE DISPLAY "NAT-SLACK".
           MOVE B"10110001" TO NB OF A
           MOVE "q" TO TX OF A
           MOVE -7 TO TB OF A
           MOVE A TO B
           IF NB OF B = B"10110001" AND TX OF B = "q" AND TB OF B = -7
              DISPLAY "PRESERVED" ELSE DISPLAY "LOST".
           STOP RUN.
