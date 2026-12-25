      *>--- conformance-case
      *> id: 2002-GR-14_8_23_3-2-2
      *> rules: [2002-GR-14.8.23.3-2, 2002-GR-14.8.23.3-13,
      *>    2014-GR-14.9.23.3-2, GR-14.9.24.4-2, 2014-GR-14.9.23.3-13,
      *>    GR-14.9.24.4-13]
      *> accept: {from: 2002}
      *> requires: [A.3-27, A.4.8, A.4.13]
      *> source-format: fixed
      *>---
      *> §2002:14.8.23.3 GR2: a USING record shorter than the
      *> fixed-length records of file-name-1 is filled when it is
      *> released, and GR13 a record of file-name-1 shorter than
      *> those of the GIVING file when it is returned: b) "If there
      *> are multiple record description entries" and "the
      *> descriptions include a SELECT WHEN clause, the rules of the
      *> SELECT WHEN clause are applied to the record to select its
      *> description. When the record is described as a national data
      *> item" "the record is filled with national space characters."
      *> Otherwise the fill is alphanumeric spaces.
      *> FU and FG have two record descriptions of one size, and a
      *> CODE-SET clause, so their SELECT WHEN clauses are evaluated
      *> (§2002:13.16.49.3 GR1). The record DDDD is selected as the
      *> national data item (in FG a national group), the record CCCC
      *> falls to OTHER, a group that is not national. Both records
      *> hold four national characters and the filled records eight;
      *> the last four are looked at one by one, as national
      *> characters for DDDD and as alphanumeric ones for CCCC, each
      *> in a sort file (SL, SX), or a file that reads what FG wrote
      *> (RG, RX), of its own. The national sequence is an alphabet
      *> of literals that puts D before C and A. FN has the two
      *> descriptions of FU and holds DDDD alone, as FE does, so SL
      *> holds no record filled otherwise. FU2 has one description,
      *> a group: c), alphanumeric spaces.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. MRGSELW.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           PROGRAM COLLATING SEQUENCE IS ISO-SEQ NAT-SEQ.
       SPECIAL-NAMES.
           ALPHABET OWN-SET IS NATIVE
           ALPHABET ISO-SEQ IS STANDARD-1
           ALPHABET NAT-SEQ FOR NATIONAL IS N"D" N"C" N"B" N"A".
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT FU ASSIGN TO "mrgselwu.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FN ASSIGN TO "mrgselwn.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FE ASSIGN TO "mrgselwe.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FU2 ASSIGN TO "mrgselwv.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT FG ASSIGN TO "mrgselwg.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RG ASSIGN TO "mrgselwg.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT RX ASSIGN TO "mrgselwg.dat"
               ORGANIZATION IS SEQUENTIAL.
           SELECT SL ASSIGN TO "mrgselwl.srt".
           SELECT SX ASSIGN TO "mrgselwx.srt".
           SELECT SS ASSIGN TO "mrgselws.srt".
       DATA DIVISION.
       FILE SECTION.
       FD FU CODE-SET IS OWN-SET.
       01 FU-N PIC N(4) SELECT WHEN IS-NAT.
          88 IS-NAT VALUE N"DDDD".
       01 FU-G SELECT WHEN OTHER.
          05 FU-K PIC N(4).
       FD FN CODE-SET IS OWN-SET.
       01 FN-N PIC N(4) SELECT WHEN FN-NAT.
          88 FN-NAT VALUE N"DDDD".
       01 FN-G SELECT WHEN OTHER.
          05 FN-K PIC N(4).
       FD FE CODE-SET IS OWN-SET.
       01 FE-N PIC N(4) SELECT WHEN FE-NAT.
          88 FE-NAT VALUE N"DDDD".
       01 FE-G SELECT WHEN OTHER.
          05 FE-K PIC N(4).
       FD FU2.
       01 FU2-R.
          05 FU2-K PIC N(4).
       FD FG CODE-SET IS OWN-SET.
       01 FG-N GROUP-USAGE IS NATIONAL SELECT WHEN IS-GN.
          05 GN-K PIC N(4).
             88 IS-GN VALUE N"DDDD".
          05 GN-R PIC N(4).
       01 FG-G SELECT WHEN OTHER.
          05 GG-K PIC N(4).
          05 GG-R PIC N(4).
       FD RG.
       01 RG-R.
          05 RG-K PIC N(4).
          05 RG-N PIC N(4).
       FD RX.
       01 RX-R.
          05 RX-K PIC N(4).
          05 RX-F PIC N(4).
          05 RX-X REDEFINES RX-F PIC X(4).
       SD SL.
       01 SL-R.
          05 SL-K PIC N(4).
          05 SL-N PIC N(4).
       SD SX.
       01 SX-R.
          05 SX-K PIC N(4).
          05 SX-F PIC N(4).
          05 SX-X REDEFINES SX-F PIC X(4).
       SD SS.
       01 SS-R.
          05 SS-K PIC N(4).
       WORKING-STORAGE SECTION.
       01 EOF-SW PIC X VALUE "N".
       01 W-N PIC N(4) VALUE N"DDDD".
       01 W-G.
          05 W-GK PIC N(4) VALUE N"CCCC".
       01 W-2.
          05 W-2K PIC N(4) VALUE N"AAAA".
       01 NR PIC N(4).
       01 XR PIC X(4).
       PROCEDURE DIVISION.
       MAIN-P.
           OPEN OUTPUT FU
           WRITE FILE FU FROM W-N
           WRITE FILE FU FROM W-G
           CLOSE FU
           OPEN OUTPUT FN
           WRITE FN-N FROM W-N
           CLOSE FN
           OPEN OUTPUT FE
           WRITE FE-N FROM W-N
           CLOSE FE
           OPEN OUTPUT FU2
           MOVE W-2 TO FU2-R
           WRITE FU2-R
           CLOSE FU2
           DISPLAY "RELEASED, NATIONAL VIEW"
           MERGE SL ON ASCENDING KEY SL-K
               USING FN FE
               OUTPUT PROCEDURE IS SHOW-SL
           DISPLAY "RELEASED, ALPHANUMERIC VIEW"
           MERGE SX ON ASCENDING KEY SX-K
               USING FU FU2
               OUTPUT PROCEDURE IS SHOW-SX
           MERGE SS ON ASCENDING KEY SS-K
               USING FU FU2
               GIVING FG
           DISPLAY "RETURNED, NATIONAL VIEW"
           OPEN INPUT RG
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               READ RG
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END PERFORM SHOW-RG-R
               END-READ
           END-PERFORM
           CLOSE RG
           DISPLAY "RETURNED, ALPHANUMERIC VIEW"
           OPEN INPUT RX
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               READ RX
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END PERFORM SHOW-RX-R
               END-READ
           END-PERFORM
           CLOSE RX
           STOP RUN.
       SHOW-SL.
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SL
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END PERFORM SHOW-SL-R
               END-RETURN
           END-PERFORM.
       SHOW-SX.
           MOVE "N" TO EOF-SW
           PERFORM UNTIL EOF-SW = "Y"
               RETURN SX
                   AT END MOVE "Y" TO EOF-SW
                   NOT AT END PERFORM SHOW-SX-R
               END-RETURN
           END-PERFORM.
       SHOW-SL-R.
           IF SL-K = N"DDDD"
               MOVE SL-N TO NR
               PERFORM CHECK-NATIONAL
           END-IF.
       SHOW-RG-R.
           IF RG-K = N"DDDD"
               MOVE RG-N TO NR
               PERFORM CHECK-NATIONAL
           END-IF.
       SHOW-SX-R.
           IF SX-K = N"CCCC"
               DISPLAY "RECORD CCCC"
               MOVE SX-X TO XR
               PERFORM CHECK-ALPHANUMERIC
           END-IF
           IF SX-K = N"AAAA"
               DISPLAY "RECORD AAAA"
               MOVE SX-X TO XR
               PERFORM CHECK-ALPHANUMERIC
           END-IF.
       SHOW-RX-R.
           IF RX-K = N"CCCC"
               DISPLAY "RECORD CCCC"
               MOVE RX-X TO XR
               PERFORM CHECK-ALPHANUMERIC
           END-IF
           IF RX-K = N"AAAA"
               DISPLAY "RECORD AAAA"
               MOVE RX-X TO XR
               PERFORM CHECK-ALPHANUMERIC
           END-IF.
       CHECK-NATIONAL.
           DISPLAY "RECORD DDDD"
           IF NR (1:1) = N" " AND NR (2:1) = N" "
              AND NR (3:1) = N" " AND NR (4:1) = N" "
               DISPLAY "  NATIONAL SPACES"
           ELSE
               DISPLAY "  WRONG FILL"
           END-IF.
       CHECK-ALPHANUMERIC.
           IF XR (1:1) = " " AND XR (2:1) = " "
              AND XR (3:1) = " " AND XR (4:1) = " "
               DISPLAY "  ALPHANUMERIC SPACES"
           ELSE
               DISPLAY "  WRONG FILL"
           END-IF.
