      *>--- conformance-case
      *> id: 2002-SR-12_2_6_2-4
      *> rules: [2002-SR-12.2.6.2-4]
      *> accept: [2002]
      *> requires: [A.4.2]
      *> source-format: fixed
      *>---
      *> §2002:12.2.6.2 SR4: "In a program definition, data-name-1 and
      *> data-name-2 shall be described with the GLOBAL clause if the
      *> program definition contains one or more program definitions."
      *> The legal side: the program contains another one, and both
      *> items have the GLOBAL clause; the contained program reads
      *> both. The tests 2002-SR-12_2_6_2-4-2 and 2002-SR-12_2_6_2-4-3
      *> hold the refusals.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OUTERP.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CURSOR IS CUR-POS
           CRT STATUS IS CRT-STAT.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 CUR-POS PIC 9(6) GLOBAL.
       01 CRT-STAT PIC X(4) GLOBAL.
       01 CUR-TXT PIC X(6) GLOBAL.
       PROCEDURE DIVISION.
           MOVE 1205 TO CUR-POS
           MOVE "0000" TO CRT-STAT
           CALL "INNERP"
           MOVE CUR-POS TO CUR-TXT
           DISPLAY "OUTER " CUR-TXT
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. INNERP.
       PROCEDURE DIVISION.
           MOVE CUR-POS TO CUR-TXT
           DISPLAY "INNER " CUR-TXT " " CRT-STAT
           MOVE 310 TO CUR-POS
           EXIT PROGRAM.
       END PROGRAM INNERP.
       END PROGRAM OUTERP.
