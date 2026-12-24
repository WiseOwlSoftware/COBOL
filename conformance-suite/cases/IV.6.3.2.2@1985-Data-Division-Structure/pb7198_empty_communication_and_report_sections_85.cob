      *>--- conformance-case
      *> id: pb7198_empty_communication_and_report_sections_85
      *> rules: [1985-FMT-IV.6.3.2.2.1]
      *> accept: [85]
      *> requires: [A.4.11, communication-facility-removed-2014]
      *> source-format: fixed
      *>---
      *> kb/Work PB7198: the general format of the Data Division
      *> structure (§1985:IV.6.3.2.2.1) prints the Communication Section
      *> and the Report Section as brackets of their own, each holding
      *> a repeated bracket of entries: the section header may be
      *> written with no entry after it. The program writes the
      *> Working-Storage Section with one item, then COMMUNICATION
      *> SECTION and REPORT SECTION, neither followed by a
      *> communication-description-entry or a report-description-entry.
      *> Derivation: no format item makes an entry of either section
      *> required, so the program is accepted and its Procedure
      *> Division runs: the DISPLAY shows the item, ONE.
      *> How it can fail: a compiler that demands a CD under
      *> COMMUNICATION SECTION or an RD under REPORT SECTION.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7198ES.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  ITEM-A PIC X(3) VALUE "ONE".
       COMMUNICATION SECTION.
       REPORT SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY ITEM-A.
           STOP RUN.
