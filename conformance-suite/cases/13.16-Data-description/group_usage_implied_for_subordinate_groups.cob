      *>--- conformance-case
      *> id: group_usage_implied_for_subordinate_groups
      *> rules: [GR-13.16.4-1, GR-13.16.4-2, GR-8.5.2.10-3,
      *>    GR-8.5.2.5-3, FMT-13.16.2, GR-13.18.60.4-1,
      *>    2014-GR-13.18.60.3-1, 2014-GR-8.5.2.4-3, 2014-GR-8.5.2.8-3,
      *>    2014-GR-13.16.3-1, 2014-GR-13.16.3-2]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> §2023:13.16.4 GR1, GR2: a group subordinate to a bit group or
      *> to a national group, without a GROUP-USAGE clause, has the
      *> clause implied. BI is then a bit group and NI a national
      *> group, each treated as one elementary item (§2023:13.18.29.4
      *> GR1b, GR2b), and FUNCTION LENGTH counts BI in boolean
      *> positions, 3 + 9 = 12, and NI in national character
      *> positions, 2 + 3 = 5 (§2023:15.50.4 RV1, RV2). MOVE "ABC" TO
      *> NI converts to national characters and fills with national
      *> spaces; MOVE of a boolean literal to BI fills with zeros on
      *> the right.
      *> Fails if the clause is not implied: BI and NI are then
      *> alphanumeric groups (§2023:13.18.29.4 GR3), and the lengths
      *> are counted in alphanumeric character positions.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. GUIMPL.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  B GROUP-USAGE BIT.
           05  BI.
               10  B1 PIC 1(3) USAGE BIT.
               10  B2 PIC 1(9) USAGE BIT.
           05  B3 PIC 1(4) USAGE BIT.
       01  N GROUP-USAGE NATIONAL.
           05  NI.
               10  N1 PIC N(2).
               10  N2 PIC N(3).
           05  N3 PIC N(4).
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
