      *>--- conformance-case
      *> id: 2002-GR-7_1_2_3-5
      *> rules: [2002-FMT-7.1.2.1]
      *> accept: [2002]
      *> files: [LIBTXT5.cpy]
      *> source-format: fixed
      *>---
      *> §2002:7.1.2.1: the COPY statement of the simplest form, a
      *> text-name alone. The text holds a LISTING directive; which
      *> lines are listed afterwards (§2002:7.1.2.3 GR5) no program can
      *> show.
      *> Fails if the text copied or the entry after the COPY statement
      *> is left out of the program.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. LISTCPY.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       >>LISTING ON
       COPY LIBTXT5.
       01  WS-AFTER PIC X(5) VALUE "AFTER".
       PROCEDURE DIVISION.
           DISPLAY WS-MSG
           DISPLAY WS-AFTER
           STOP RUN.
