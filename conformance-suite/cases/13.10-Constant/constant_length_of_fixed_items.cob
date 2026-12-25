      *>--- conformance-case
      *> id: constant_length_of_fixed_items
      *> rules: [SR-13.10.3-10, SR-13.10.3-12, 2002-SR-13.9.2-10,
      *>    2014-SR-13.10.2-10, 2014-SR-13.10.2-12, 2002-SR-13.9.2-11, 2014-SR-13.10.2-11, SR-13.10.3-11]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2014:13.10.2 SR10: "Data-name-1 and data-name-2 shall not be
      *> described with the ANY LENGTH clause." SR12 bars
      *> dynamic-length elementary items and variable-length groups.
      *> The contained program has a parameter described with ANY
      *> LENGTH beside the items of fixed length that its constants
      *> measure: an elementary item of 7 characters, and a group of 3
      *> + 3 * 2 = 9 with a table of a fixed number of occurrences. A
      *> constant from BYTE-LENGTH is compared with FUNCTION
      *> BYTE-LENGTH of the same item, since the number of bytes in a
      *> character is the implementor's.
      *> Fails if the constants are refused beside the ANY LENGTH item,
      *> or a length is wrong.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLEN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ARG PIC X(3) VALUE "ARG".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "CONSTLN2" USING W-ARG
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CONSTLN2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-ITEM  PIC X(7).
       01  W-GROUP.
           05  W-HEAD PIC X(3).
           05  W-TAB  PIC X(2) OCCURS 3 TIMES.
       01  C-ITEM  CONSTANT AS LENGTH OF W-ITEM.
       01  C-GROUP CONSTANT AS LENGTH OF W-GROUP.
       01  C-BYTES CONSTANT AS BYTE-LENGTH OF W-ITEM.
       01  W-1     PIC X(C-ITEM) VALUE ALL "*".
       01  W-2     PIC X(C-GROUP) VALUE ALL "+".
       LINKAGE SECTION.
       01  L-ANY   PIC X ANY LENGTH.
       PROCEDURE DIVISION USING L-ANY.
       SUB-P.
           DISPLAY "[" L-ANY "]"
           DISPLAY "[" W-1 "]"
           DISPLAY "[" W-2 "]"
           IF FUNCTION BYTE-LENGTH (W-ITEM) = C-BYTES
               DISPLAY "BYTES ALIKE"
           ELSE
               DISPLAY "BYTES DIFFER"
           END-IF
           EXIT PROGRAM.
       END PROGRAM CONSTLN2.
       END PROGRAM CONSTLEN.
