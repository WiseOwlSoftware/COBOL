      *>--- conformance-file
      *> source-format: fixed
      *>---
      *>--- test
      *> id: 1985-FMT-IV_6_2_3_1
      *> rules: [1985-FMT-IV.6.2.3.1]
      *> accept: [85]
      *>---
      *> §1985:IV.6.2.3.1 (Structure). An output test: the program must
      *> translate and run at 85 and DISPLAY exactly the lines its .out
      *> holds, the outcome the rule requires. Placed from the audit's
      *> draft, confirmed by scripts/spec/place_witnesses.py (kb/Work
      *> PB4995).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. ENVSTR.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER.
       OBJECT-COMPUTER.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "ENV OK".
           EXIT PROGRAM.
       END PROGRAM ENVSTR.
      *>--- test
      *> id: pb5167-empty-repository
      *> rules: [1985-FMT-IV.6.2.3.1]
      *> portable: unverified
      *>---
      * X3.23-1985 IV 6.2.3.1 prints the CONFIGURATION SECTION with
      * three paragraphs, SOURCE-COMPUTER, OBJECT-COMPUTER and
      * SPECIAL-NAMES; the REPOSITORY paragraph is ISO 2002's. Each
      * REPOSITORY entry was refused at 85, the empty paragraph was
      * not (kb/Work PB5167); it is refused with COBOL0900, the
      * construct row repository-paragraph-2002.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5167R.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       REPOSITORY.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "EMPTY REPOSITORY".
           STOP RUN.
      *>--- test
      *> id: pb5167-input-output-without-file-control
      *> rules: [1985-FMT-IV.6.2.3.1]
      *> portable: unverified
      *>---
      * X3.23-1985 IV 6.2.3.1 prints the INPUT-OUTPUT SECTION as
      * "INPUT-OUTPUT SECTION. FILE-CONTROL. {file-control-entry} ...
      * [ I-O-CONTROL. ... ]": FILE-CONTROL is not bracketed. The
      * section below writes I-O-CONTROL alone; it compiled and ran at
      * 85 (kb/Work PB5167). ISO 2002 brackets the paragraph, so the
      * refusal is the construct row file-control-entry-optional-2002
      * (COBOL0900) and the program is accepted from 2002
      * (l1c16_io_section_paragraphs).
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB5167S.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       I-O-CONTROL.
       DATA DIVISION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           DISPLAY "NO FILE-CONTROL".
           STOP RUN.
