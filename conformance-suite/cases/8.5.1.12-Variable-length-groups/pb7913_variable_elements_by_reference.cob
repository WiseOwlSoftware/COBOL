      *>--- conformance-case
      *> id: pb7913_variable_elements_by_reference
      *> rules: [GR-8.5.1.12.2-p2,
      *>    GR-14.2.3-8]
      *> accept: {from: 2014}
      *> requires: [A.4.4, A.4.5]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> kb/Work PB7913. The same pair as argument and BY REFERENCE
      *> formal. §2023:14.8.2.2 (§2014:14.8.2.1): the two "shall be
      *> compatible" as the variable-length groups clause says.
      *> §2023:14.2.3 GR8: "the activated runtime element operates as
      *> if the formal parameter occupies the same storage area as the
      *> argument".
      *>  1  the formal's first element is the argument's, its second
      *>     one is past the argument's capacity: spaces and a
      *>     zero-length item
      *>  2  nothing past the capacity was stored: the capacity stays 1
      *>  4  a store into element 3 creates it, §2023:8.5.1.9.3
      *>     (§2014:8.5.1.6.3.2): "the capacity of the table is
      *>     increased to the value given by the subscript"; element 1
      *>     keeps what the callee did not store
      *>  5  a space stored into the inner table of element 4 creates
      *>     it
      *>  6  a fixed argument of three elements, a dynamic formal
      *>  7  the formal ends with two: the argument's third element is
      *>     space filled (§2023:14.6.9.2 item 2), its inner table's
      *>     capacity kept
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913C.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 WS-C PIC 9.
       01 VG.
          05 VH PIC X VALUE "h".
          05 VT OCCURS DYNAMIC CAPACITY IN CV FROM 1.
             10 VF PIC X.
             10 VD PIC X DYNAMIC LENGTH.
             10 VU PIC X OCCURS DYNAMIC CAPACITY IN CU.
       01 FG.
          05 FH PIC X VALUE "k".
          05 FT OCCURS 3.
             10 FF PIC X.
             10 FD1 PIC X DYNAMIC LENGTH.
             10 FU PIC X OCCURS DYNAMIC CAPACITY IN CFU.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "a" TO VF (1)
           MOVE "first" TO VD (1)
           MOVE "u" TO VU (1 1)
           MOVE "v" TO VU (1 2)
           CALL "PB7913R" AS NESTED USING VG
           MOVE CV TO WS-C
           DISPLAY "2 " WS-C
           CALL "PB7913S" AS NESTED USING VG
           MOVE CV TO WS-C
           DISPLAY "4 " WS-C " " VH VF (1) "[" VD (1) "]" VU (1 1)
             VU (1 2) VU (1 3) VF (3) "[" VD (3) "]"
           CALL "PB7913T" AS NESTED USING VG
           MOVE CV TO WS-C
           DISPLAY "5 " WS-C " " VU (4 1) "."
           MOVE "l" TO FF (1)
           MOVE "m" TO FF (2)
           MOVE "n" TO FF (3)
           MOVE "ll" TO FD1 (1)
           MOVE "mm" TO FD1 (2)
           MOVE "nn" TO FD1 (3)
           MOVE "3" TO FU (3 1)
           CALL "PB7913V" AS NESTED USING FG
           DISPLAY "7 " FH FF (1) "[" FD1 (1) "]" FF (2) "[" FD1 (2)
             "]" FF (3) "[" FD1 (3) "]" FU (3 1) "."
           STOP RUN.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913R.
       DATA DIVISION.
       LINKAGE SECTION.
       01 RA.
          05 RHX PIC X.
          05 RT OCCURS 4.
             10 RFX PIC X.
             10 RD1 PIC X DYNAMIC LENGTH.
             10 RUX PIC X OCCURS DYNAMIC CAPACITY IN CRU.
       PROCEDURE DIVISION USING RA.
           DISPLAY "1 " RHX RFX (1) "[" RD1 (1) "]" RUX (1 1) RUX (1 2)
             "[" RFX (2) "]" "[" RD1 (2) "]"
           MOVE "A" TO RFX (1)
           GOBACK.
       END PROGRAM PB7913R.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 SA.
          05 SH PIC X.
          05 ST OCCURS 4.
             10 SF PIC X.
             10 SD1 PIC X DYNAMIC LENGTH.
             10 SU PIC X OCCURS DYNAMIC CAPACITY IN CSU.
       PROCEDURE DIVISION USING SA.
           MOVE "1st" TO SD1 (1)
           MOVE "w" TO SU (1 3)
           MOVE "third" TO SD1 (3)
           GOBACK.
       END PROGRAM PB7913S.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913T.
       DATA DIVISION.
       LINKAGE SECTION.
       01 TA.
          05 TH PIC X.
          05 TT OCCURS 4.
             10 TF PIC X.
             10 TD1 PIC X DYNAMIC LENGTH.
             10 TU PIC X OCCURS DYNAMIC CAPACITY IN CTU.
       PROCEDURE DIVISION USING TA.
           MOVE SPACE TO TU (4 1)
           GOBACK.
       END PROGRAM PB7913T.

       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7913V.
       DATA DIVISION.
       LINKAGE SECTION.
       01 WS-D PIC 9.
       01 UA.
          05 UH PIC X.
          05 UT OCCURS DYNAMIC CAPACITY IN CUT.
             10 UF PIC X.
             10 UD1 PIC X DYNAMIC LENGTH.
             10 UU PIC X OCCURS DYNAMIC CAPACITY IN CUU.
       PROCEDURE DIVISION USING UA.
           DISPLAY "6 " UH UF (3) "[" UD1 (3) "]" UU (3 1)
           MOVE "M" TO UF (2)
           SET CUT TO 2
           GOBACK.
       END PROGRAM PB7913V.
       END PROGRAM PB7913C.
