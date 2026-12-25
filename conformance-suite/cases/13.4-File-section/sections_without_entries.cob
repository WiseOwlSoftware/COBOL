      *>--- conformance-case
      *> id: sections_without_entries
      *> rules: [FMT-13.4.2, FMT-13.5.2, FMT-13.7.2, 2014-FMT-13.4.1,
      *>    2014-FMT-13.5.1, 2014-FMT-13.7.1, 2002-FMT-13.3.1,
      *>    2002-FMT-13.4.1, 2002-FMT-13.6.1, 2014-FMT-13.2.1,
      *>    FMT-13.2.1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:13.4.2, §2023:13.5.2, §2023:13.7.2: the entries of the
      *> file, working-storage and linkage sections stand in brackets,
      *> so each section header may stand alone. NOENTRY has the three
      *> headers and no entry, and is called and returns.
      *> Fails if a section header without an entry is refused.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SECMAIN.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W PIC X(4) VALUE "BACK".
       PROCEDURE DIVISION.
       MAIN-P.
           CALL "NOENTRY".
           DISPLAY W.
           STOP RUN.
       END PROGRAM SECMAIN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. NOENTRY.
       DATA DIVISION.
       FILE SECTION.
       WORKING-STORAGE SECTION.
       LINKAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY "CALLED".
           GOBACK.
       END PROGRAM NOENTRY.
