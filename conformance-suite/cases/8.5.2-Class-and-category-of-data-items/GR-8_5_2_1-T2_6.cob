      *>--- conformance-case
      *> id: GR-8_5_2_1-T2_6
      *> rules: [GR-8.5.2.1-T2.6, GR-8.5.2.10-4, 2014-GR-8.5.2.8-4,
      *>    2002-GR-8.5.2.7-5, 2002-AR-15.2-8, 2014-AR-15.3-8,
      *>    AR-15.3-9, 2002-GR-8.5.2-T3.5, 2014-GR-8.5.2-T3.5,
      *>    GR-8.5.2.1-T2.2, 2014-GR-8.5.2-T3.2, 2002-GR-8.5.2-T3.2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:8.5.2.1. Table 2: items of class national.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DOF01.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  NN              PIC N(3) VALUE N"ABC".
       01  NE              PIC NBN.
       01  NNE             PIC ZZ9.9 USAGE NATIONAL.
       01  NG              GROUP-USAGE NATIONAL.
           05  NG1         PIC N(2) VALUE N"GH".
           05  NG2         PIC N(1) VALUE N"I".
       PROCEDURE DIVISION.
       MAIN-P.
           MOVE N"XY" TO NE
           MOVE 12.5 TO NNE
           IF FUNCTION DISPLAY-OF(NN) = FUNCTION DISPLAY-OF(N"ABC")
               DISPLAY "NAT=OK"
           ELSE
               DISPLAY "NAT=BAD"
           END-IF
           IF FUNCTION DISPLAY-OF(NE) = FUNCTION DISPLAY-OF(N"X Y")
               DISPLAY "NAT-ED=OK"
           ELSE
               DISPLAY "NAT-ED=BAD"
           END-IF
           IF FUNCTION DISPLAY-OF(NNE) = FUNCTION DISPLAY-OF(N" 12.5")
               DISPLAY "NUM-ED=OK"
           ELSE
               DISPLAY "NUM-ED=BAD"
           END-IF
           IF FUNCTION DISPLAY-OF(NG) = FUNCTION DISPLAY-OF(N"GHI")
               DISPLAY "NAT-GRP=OK"
           ELSE
               DISPLAY "NAT-GRP=BAD"
           END-IF
           IF FUNCTION DISPLAY-OF(N"LIT")
                 = FUNCTION DISPLAY-OF(N"L" & N"IT")
               DISPLAY "NAT-LIT=OK"
           ELSE
               DISPLAY "NAT-LIT=BAD"
           END-IF
           IF FUNCTION NATIONAL-OF(
                 FUNCTION DISPLAY-OF(FUNCTION NATIONAL-OF("FN")))
                 = FUNCTION NATIONAL-OF("FN")
               DISPLAY "NAT-FN=OK"
           ELSE
               DISPLAY "NAT-FN=BAD"
           END-IF
           STOP RUN.
