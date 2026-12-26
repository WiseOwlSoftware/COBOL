      *>--- conformance-case
      *> id: constant_record
      *> rules: [FMT-13.18.15.2, GR-13.11.1-p1, 2014-GR-8.6.3-p13,
      *>    2014-GR-13.18.15-p1, 2014-SR-13.16.2-6, GR-8.6.4-p13,
      *>    GR-13.18.15.1-p1, FMT-13.16.2, SR-13.16.3-4, SR-13.16.3-6,
      *>    2014-SR-13.16.2-4]
      *> accept: {from: 2014}
      *> source-format: fixed
      *>---
      *> ISO §2023:13.18.15 CONSTANT RECORD clause (2014) — a STRUCTURED
      *> constant: the record's content is its normal initial content
      *> (§2023:13.18.15.4 GR1 — as though the record had been the subject
      *> of INITIALIZE … WITH FILLER ALL TO VALUE THEN TO DEFAULT), and
      *> the content cannot be modified (§2023:13.18.15.1; SR2's receiving
      *> rejection is the negative twin constant-record-store.cob).
      *> Reads are ordinary: elementary and group DISPLAY, a MOVE
      *> source, and a relation operand.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. KONSTRECP10CT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CFG CONSTANT RECORD.
          05 CFG-TAG  PIC X(4)  VALUE "COBL".
          05 CFG-VER  PIC 9(2)  VALUE 23.
          05 FILLER   PIC X(2)  VALUE "--".
          05 CFG-NAME PIC X(6)  VALUE "KONST".
       01 W-OUT PIC X(4).
       01  CFG-VER-E PIC Z9.
       PROCEDURE DIVISION.
       MAIN.
           DISPLAY "TAG=" CFG-TAG.
           MOVE CFG-VER TO CFG-VER-E
           DISPLAY "VER=" CFG-VER-E.
           DISPLAY "REC=" CFG.
           MOVE CFG-TAG TO W-OUT.
           DISPLAY "MOVED=" W-OUT.
           IF CFG-VER > 20 DISPLAY "REL-OK" END-IF.
           STOP RUN.
