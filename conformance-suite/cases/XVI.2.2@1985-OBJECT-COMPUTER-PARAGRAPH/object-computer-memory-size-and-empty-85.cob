      *>--- conformance-case
      *> id: object-computer-memory-size-and-empty-85
      *> rules: [1985-FMT-XVI.2.2.2, 1985-FMT-XVI.2.3.2,
      *>    1985-FMT-VI.4.4.2]
      *> accept: [85]
      *> requires: [segment-limit-removed-2002,
      *>    segment-numbers-removed-2002]
      *> source-format: fixed
      *>---
      *> §1985:XVI.2.2.2: every phrase after OBJECT-COMPUTER. is
      *> optional, the computer-name included; MEMORY SIZE takes WORDS,
      *> CHARACTERS or MODULES, SIZE is not underlined, and IS of
      *> SEGMENT-LIMIT IS (§1985:XVI.2.3.2) is not underlined.
      *> OCMEM1 writes MEMORY SIZE with WORDS, the collating sequence
      *> and SEGMENT-LIMIT 20 without IS: its alphabet puts B before A,
      *> so "B" is less than "A". OCMEM2 writes CHARACTERS, OCMEM3
      *> MEMORY without SIZE and MODULES, OCMEM4 the paragraph header
      *> alone. Each program is translated and shows its line.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCMEM1.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER
           MEMORY SIZE 8000 WORDS
           PROGRAM COLLATING SEQUENCE IS BA
           SEGMENT-LIMIT 20.
       SPECIAL-NAMES.
           ALPHABET BA IS "B" "A".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A-ITEM PIC X VALUE "A".
       01  B-ITEM PIC X VALUE "B".
       PROCEDURE DIVISION.
       M-S SECTION 10.
       M-P.
           IF B-ITEM IS LESS THAN A-ITEM
               DISPLAY "WORDS, B BEFORE A"
           ELSE
               DISPLAY "WORDS, A BEFORE B".
           PERFORM O-S.
           CALL "OCMEM2".
           CALL "OCMEM3".
           CALL "OCMEM4".
           STOP RUN.
       O-S SECTION 20.
       O-P.
           DISPLAY "SEGMENT 20".
       END PROGRAM OCMEM1.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCMEM2.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER MEMORY SIZE 64000 CHARACTERS.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "CHARACTERS".
           EXIT PROGRAM.
       END PROGRAM OCMEM2.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCMEM3.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER. SUITE-COMPUTER MEMORY 12 MODULES.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "MODULES".
           EXIT PROGRAM.
       END PROGRAM OCMEM3.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. OCMEM4.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       OBJECT-COMPUTER.
       PROCEDURE DIVISION.
       M-P.
           DISPLAY "HEADER ALONE".
           EXIT PROGRAM.
       END PROGRAM OCMEM4.
