      *>--- conformance-case
      *> id: pb5606-same-as-section-list-ws
      *> rules: [2002-SR-13.16.47.2-7]
      *> accept: [2002]
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> Derived from pb5606-same-as-section-list: its entries and
      *> statements, its record in WORKING-STORAGE in place of a
      *> COMMUNICATION SECTION. The rules it names are the clauses' own
      *> and the record's section is incidental to them; the
      *> communications facility is an optional element (§2002:A), so
      *> this twin is the portable test. Where the notes below speak of
      *> the CD entry, read the record in WORKING-STORAGE.
      *> kb/Work PB5606. §2002:13.16.47.2 SR7: "Data-name-1 shall reference an
      *> elementary item or a level 1 group item described in the file,
      *> working-storage, local-storage, or linkage section." A CD record
      *> entry may copy a working-storage description: C1 SAME AS W1B takes
      *> PIC X(4) from W1B, so MOVE "ABCD" TO C1 stores all four characters.
      *> The communication-section target is refused
      *> (pb5606-same-as-communication-item). Why it can fail: the legal
      *> target is refused for the CD it sits beside, or the copy loses its
      *> description (C1 shows fewer than four characters).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5606CW.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W1B PIC X(4).
       01  CDREC.
           05 C1 SAME AS W1B.
       PROCEDURE DIVISION.
           MOVE "ABCD" TO C1
           DISPLAY C1.
           STOP RUN.
