      *>--- conformance-case
      *> id: g2-dde-same-as-co-clauses-ws
      *> rules: [2002-SR-13.14.2-12, 2014-SR-13.16.2-12]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Derived from g2-dde-same-as-co-clauses: its entries and
      *> statements, its record in WORKING-STORAGE in place of a
      *> COMMUNICATION SECTION. The rules it names are the clauses' own
      *> and the record's section is incidental to them; the
      *> communications facility is an optional element (§2002:A), so
      *> this twin is the portable test. Where the notes below speak of
      *> the CD entry, read the record in WORKING-STORAGE.
      *> §2002:13.14.2 SR12 - "The SAME AS clause shall not be
      *> specified in the same data description entry with any clauses
      *> except entry-name, EXTERNAL, GLOBAL, level-number, and
      *> OCCURS." Each permitted co-clause is written: GLOBAL and
      *> EXTERNAL on level 1 entries in working-storage, OCCURS on an
      *> entry of a record after a CD, and a bare SAME AS there too.
      *> Refusing any fails the case. Each subject takes WT's
      *> description, PIC X(4) (§2002:13.16.47.3 GR1), so "EF" pads to
      *> "EF ", CDREC is 12 positions, and WG and WX pad likewise.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2DDP13W.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WT PIC X(4).
       01  WG IS GLOBAL SAME AS WT.
       01  WX IS EXTERNAL SAME AS WT.
       01  L PIC 99.
       01  CDREC.
           05 B1 SAME AS WT.
           05 B2 SAME AS WT OCCURS 2.
       01  L-E PIC Z9.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO B1
           MOVE "EF" TO B2(1)
           MOVE "GHIJ" TO B2(2)
           MOVE FUNCTION LENGTH(CDREC) TO L
           MOVE L TO L-E
           DISPLAY "CDREC=[" CDREC "] LEN=" L-E
           MOVE "KL" TO WG
           MOVE "MN" TO WX
           DISPLAY "WG=[" WG "] WX=[" WX "]"
           STOP RUN.
