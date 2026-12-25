      *>--- conformance-case
      *> id: data-division-sections-without-entries-85
      *> rules: [1985-FMT-IV.6.3.2.2.1, 1985-GR-III.2-p274]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.6.3.2.2.1: in the format of the Data Division the
      *> entries of the FILE SECTION, of the WORKING-STORAGE SECTION and
      *> of the LINKAGE SECTION stand in brackets of their own, so each
      *> header may be written with no entry after it. Fails if a header
      *> is refused because no entry follows.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. DDNOENT.
       DATA DIVISION.
       FILE SECTION.
       WORKING-STORAGE SECTION.
       LINKAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "THREE HEADERS".
           STOP RUN.
