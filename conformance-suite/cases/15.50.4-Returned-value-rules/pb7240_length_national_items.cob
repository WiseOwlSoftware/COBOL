*>--- conformance-case
*> id: pb7240_length_national_items
*> rules: [RV-15.50.4-2, RV-15.50.4-6, RV-15.14.4-1, RV-15.14.4-5,
*>    DOC-A.4.5-1, 2014-RV-15.46.3-2, 2014-RV-15.46.3-6]
*> accept: {from: 2014}
*> requires: [A.4.5]
*> source-format: free
*> portable: unverified
*>---
      *> FUNCTION LENGTH AND BYTE-LENGTH OVER EVERY SHAPE OF NATIONAL OPERAND.
      *> 15.50.4 RV2: a national group item, an elementary item of usage national or a national literal
      *>   counts NATIONAL CHARACTER POSITIONS.
      *> 15.50.4 RV6: "If argument-1 is a dynamic-length elementary item, the current length of argument-1
      *>   in bytes is returned." It names dynamic-length items whatever their usage, so a PIC N DYNAMIC
      *>   LENGTH item holding N"abc" gives 6 (2 bytes a position, D-N1), the same as BYTE-LENGTH (15.14.4
      *>   RV5). The canonical PDF (page 903) and the 2014 text (15.46.3 RV6) read the same.
      *> 15.14.4 RV1: BYTE-LENGTH counts bytes: 2 a national position (D-N1).
      *> 8.4.3.3.4 GR5/GR6: a reference-modified item is a unique ELEMENTARY item of identifier-1's usage,
      *>   so a slice of the dynamic item is not itself a dynamic-length item and RV2 counts its positions.
      *> 13.18.2.4 GR1b: an ANY LENGTH formal takes its argument's length, here 3 national positions, and
      *>   it is not a dynamic-length item, so RV2 counts positions even when the argument is one.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7240.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 D  PIC N DYNAMIC LENGTH.
       01 F  PIC N(3).
       01 G  GROUP-USAGE NATIONAL.
          05 GA PIC N(2).
          05 GB PIC N(3).
       01 R  PIC 9(3).
01  R-E PIC ZZ9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           MOVE N"abc" TO D
           MOVE N"abc" TO F
           MOVE FUNCTION LENGTH(F) TO R
           MOVE R TO R-E
           DISPLAY "LEN F      " R-E
           MOVE FUNCTION BYTE-LENGTH(F) TO R
           MOVE R TO R-E
           DISPLAY "BYT F      " R-E
           MOVE FUNCTION LENGTH(N"abc") TO R
           MOVE R TO R-E
           DISPLAY "LEN N-LIT  " R-E
           MOVE FUNCTION BYTE-LENGTH(N"abc") TO R
           MOVE R TO R-E
           DISPLAY "BYT N-LIT  " R-E
           MOVE FUNCTION LENGTH(D) TO R
           MOVE R TO R-E
           DISPLAY "LEN D      " R-E
           MOVE FUNCTION BYTE-LENGTH(D) TO R
           MOVE R TO R-E
           DISPLAY "BYT D      " R-E
           MOVE FUNCTION LENGTH(G) TO R
           MOVE R TO R-E
           DISPLAY "LEN G      " R-E
           MOVE FUNCTION BYTE-LENGTH(G) TO R
           MOVE R TO R-E
           DISPLAY "BYT G      " R-E
           MOVE FUNCTION LENGTH(F(2:2)) TO R
           MOVE R TO R-E
           DISPLAY "LEN F(2:2) " R-E
           MOVE FUNCTION BYTE-LENGTH(F(2:2)) TO R
           MOVE R TO R-E
           DISPLAY "BYT F(2:2) " R-E
           MOVE FUNCTION LENGTH(D(2:2)) TO R
           MOVE R TO R-E
           DISPLAY "LEN D(2:2) " R-E
           MOVE FUNCTION BYTE-LENGTH(D(2:2)) TO R
           MOVE R TO R-E
           DISPLAY "BYT D(2:2) " R-E
           MOVE FUNCTION LENGTH(G(2:3)) TO R
           MOVE R TO R-E
           DISPLAY "LEN G(2:3) " R-E
           MOVE FUNCTION BYTE-LENGTH(G(2:3)) TO R
           MOVE R TO R-E
           DISPLAY "BYT G(2:3) " R-E
           CALL "PB7240A" USING F D
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7240A.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 S  PIC 9(3).
01  S-E PIC ZZ9.
       LINKAGE SECTION.
       01 A  PIC N ANY LENGTH.
       01 B  PIC N ANY LENGTH.
       PROCEDURE DIVISION USING A B.
           MOVE FUNCTION LENGTH(A) TO S
           MOVE S TO S-E
           DISPLAY "LEN A      " S-E
           MOVE FUNCTION BYTE-LENGTH(A) TO S
           MOVE S TO S-E
           DISPLAY "BYT A      " S-E
           MOVE FUNCTION LENGTH(A(2:2)) TO S
           MOVE S TO S-E
           DISPLAY "LEN A(2:2) " S-E
           MOVE FUNCTION LENGTH(B) TO S
           MOVE S TO S-E
           DISPLAY "LEN B      " S-E
           MOVE FUNCTION BYTE-LENGTH(B) TO S
           MOVE S TO S-E
           DISPLAY "BYT B      " S-E
           GOBACK.
       END PROGRAM PB7240A.
       END PROGRAM PB7240.
