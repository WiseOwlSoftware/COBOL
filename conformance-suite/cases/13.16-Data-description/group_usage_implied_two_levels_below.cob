      *>--- conformance-case
      *> id: group_usage_implied_two_levels_below
      *> rules: [2002-GR-13.14.3-1, 2002-GR-13.14.3-2,
      *>    2014-GR-13.16.3-1, 2014-GR-13.16.3-2, GR-13.16.4-1,
      *>    GR-13.16.4-2]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.16.4 GR1 and GR2 (§2002:13.14.3, §2014:13.16.3 the
      *> same): "If the subject of the entry is a group item that is
      *> subordinate to a bit group and a GROUP-USAGE BIT clause is not
      *> specified, a GROUP-USAGE BIT clause is implied for the subject
      *> of the entry", and the same for a national group. BI and NI are
      *> two levels below the entry that has the clause; the groups BM
      *> and NM between them have only the implied one. BI is a bit
      *> group, so MOVE treats it as an elementary boolean item of 3 + 9
      *> = 12 positions: B"10110" is aligned at the left and filled with
      *> zeros, so B1 is B"101" and B2 B"100000000". FUNCTION LENGTH
      *> counts the boolean positions of BI, 12. NI is a national group
      *> of 2 + 3 = 5 national positions: MOVE "ABC" converts to
      *> national characters and fills with national spaces, so N1 is
      *> N"AB" and N2 N"C  ". LENGTH of NI is 5. A compiler that implies
      *> the clause only directly below an entry that writes it takes BI
      *> and NI for alphanumeric groups: the lengths then count bytes,
      *> and the MOVEs convert nothing.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUIMPL2.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B GROUP-USAGE BIT.
           05  BM.
               10  BI.
                   15  B1 PIC 1(3) USAGE BIT.
                   15  B2 PIC 1(9) USAGE BIT.
               10  B3 PIC 1(4) USAGE BIT.
       01  N GROUP-USAGE NATIONAL.
           05  NM.
               10  NI.
                   15  N1 PIC N(2).
                   15  N2 PIC N(3).
               10  N3 PIC N(4).
       PROCEDURE DIVISION.
       MAIN-P.
           IF FUNCTION LENGTH(BI) = 12
               DISPLAY "BI HAS 12 BOOLEAN POSITIONS"
           ELSE DISPLAY "BI HAS ANOTHER LENGTH" END-IF.
           IF FUNCTION LENGTH(NI) = 5
               DISPLAY "NI HAS 5 NATIONAL POSITIONS"
           ELSE DISPLAY "NI HAS ANOTHER LENGTH" END-IF.
           MOVE B"10110" TO BI.
           IF B1 = B"101" AND B2 = B"100000000"
               DISPLAY "BI RECEIVES AS BOOLEAN"
           ELSE DISPLAY "BI RECEIVES OTHERWISE" END-IF.
           MOVE "ABC" TO NI.
           IF N1 = N"AB" AND N2 = N"C  "
               DISPLAY "NI RECEIVES AS NATIONAL"
           ELSE DISPLAY "NI RECEIVES OTHERWISE" END-IF.
           STOP RUN.
