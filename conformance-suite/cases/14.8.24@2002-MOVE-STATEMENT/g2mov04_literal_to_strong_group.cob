      *>--- conformance-case
      *> id: g2mov04_literal_to_strong_group
      *> rules: [2002-SR-14.8.24.2-2, 2014-SR-14.9.24.2-2,
      *>    SR-14.9.25.3-2, 2002-GR-13.16.27.3-3, 2014-GR-13.18.29.3-3,
      *>    GR-13.18.29.4-3]
      *> source-format: fixed
      *> flag: {kind: syntax, at: {from: 2002}, why: "SR2 of MOVE refuses
      *>     what an alphanumeric group item would take"}
      *> control: g2mov04_literal_to_strong_group-control
      *>---
      *> §2002:14.8.24.2 SR2 - "If identifier-2 references a strongly-
      *>   typed group item, identifier-1 shall be specified and be
      *>   described as a group item of the same type." Here literal-1
      *>   is specified, not identifier-1, and the receiver SG is of
      *>   the strong type TS, so the MOVE is refused at its line.
      *>   Fails if a literal of the group's length slips past, as it
      *>   may into an alphanumeric group item, which SG is not
      *>   (§2002:13.16.27.3 GR3).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2MOV04.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 TS TYPEDEF STRONG.
          05 TA PIC X(3).
          05 TB PIC 9(2).
       01 SG TYPE TS.
       01 SH TYPE TS.
       PROCEDURE DIVISION.
       MAIN.
           MOVE "XYZ" TO TA OF SH.
           MOVE 34 TO TB OF SH.
<<         MOVE "ABC12" TO SG.
           STOP RUN.
