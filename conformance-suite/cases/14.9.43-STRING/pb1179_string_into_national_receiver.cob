*>--- conformance-case
*> id: pb1179_string_into_national_receiver
*> rules: [GR-14.9.43.4-1, GR-14.9.43.4-2, GR-14.9.43.4-3,
*>    GR-14.9.43.4-6, GR-14.9.43.4-7, 2014-GR-14.9.39.3-1,
*>    2014-GR-14.9.39.3-2, 2014-GR-14.9.39.3-3, 2014-GR-14.9.39.3-6,
*>    2014-GR-14.9.39.3-7, 2002-GR-14.8.39.3-2, 2002-GR-14.8.39.3-3,
*>    2002-GR-14.8.39.3-7, SR-14.9.43.3-1, 2014-SR-14.9.39.2-1,
*>    2002-SR-14.8.39.2-1, 2002-GR-14.8.39.3-6]
*> accept: {from: 2002}
*> source-format: free
*>---
      *> PB1179 - ISO 14.9.43.3 SR1 admits an identifier-3 of usage
      *>   national; 14.9.43.4 GR3 a) moves the characters national-to-
      *>   national when identifier-3 is class national, and GR7 changes
      *>   only the positions written; GR2 makes a figurative constant an
      *>   implicit ONE-character item of identifier-3's usage.
      *> cite.py --check 14.9.43.3 "all identifiers, except identifier-4,
      *>   shall be described implicitly or explicitly as usage display or
      *>   national" -> OK  14.9.43.3 1)
      *> cite.py --find "national-to-national moves" -> OK  14.9.43.4 3) a)
      *> Derivation (national receivers; unwritten positions keep content):
      *>   A NS "AB-C" into NOUT "........": "AB-C....".
      *>   B "AB" (delimited by N"-") then N"-Z" into NB "XXXXXX": "AB-ZXX".
      *>   C pointer 3 into "........": positions 3-6 written, pointer 7:
      *>     "..AB-C..".
      *>   G a GROUP-USAGE NATIONAL receiver "......": "XY" written at the
      *>     start: NG1 "XY." NG2 "...".
      *>   F SPACE (one national space) into "....": " ...".
*>   H SPACE as literal-2 (GR2: "literal-1 or literal-2"): one national
*>     space, which stands at 2 of N"A BC": "A...". Fails if the
*>     delimiter stays an alphanumeric space and is never found.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB1179.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 NS PIC N(4) VALUE N"AB-C".
       01 NOUT PIC N(8) VALUE N"........".
       01 NB PIC N(6) VALUE N"XXXXXX".
       01 NP PIC 99 VALUE 3.
       01 NG GROUP-USAGE NATIONAL.
          05 NG1 PIC N(3) VALUE N"...".
          05 NG2 PIC N(3) VALUE N"...".
       01 NX PIC N(2) VALUE N"XY".
       01 NF PIC N(4) VALUE N"....".
       PROCEDURE DIVISION.
           STRING NS DELIMITED BY SIZE INTO NOUT
           IF NOUT = N"AB-C...."
               DISPLAY "A AB-C...."
           ELSE
               DISPLAY "A WRONG"
           END-IF
           STRING NS DELIMITED BY N"-" N"-Z" DELIMITED BY SIZE INTO NB
           IF NB = N"AB-ZXX"
               DISPLAY "B AB-ZXX"
           ELSE
               DISPLAY "B WRONG"
           END-IF
           MOVE N"........" TO NOUT
           STRING NS DELIMITED BY SIZE INTO NOUT WITH POINTER NP
           IF NOUT = N"..AB-C.." AND NP = 7
               DISPLAY "C ..AB-C.. 07"
           ELSE
               DISPLAY "C WRONG"
           END-IF
           STRING NX DELIMITED BY SIZE INTO NG
           IF NG1 = N"XY." AND NG2 = N"..."
               DISPLAY "G XY. ..."
           ELSE
               DISPLAY "G WRONG"
           END-IF
           STRING SPACE DELIMITED BY SIZE INTO NF
           IF NF = N" ..."
               DISPLAY "F  ..."
           ELSE
               DISPLAY "F WRONG"
           END-IF
           MOVE N"...." TO NF
           STRING N"A BC" DELIMITED BY SPACE INTO NF
           IF NF = N"A..."
               DISPLAY "H A..."
           ELSE
               DISPLAY "H WRONG"
           END-IF
           STOP RUN.
