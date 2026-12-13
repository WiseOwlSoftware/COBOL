      *>--- conformance-case
      *> id: pb7028_section_header_forms_85
      *> rules: [1985-SR-III.2-p275]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> kb/Work PB7028: §1985:III.2 p275 (cite.py: OK): "Section Header.
      *> A combination of words followed by a separator period that
      *> indicates the beginning of a section in the Environment, Data,
      *> and Procedure Division." In the Environment and Data Divisions
      *> the header is composed of reserved words (CONFIGURATION SECTION.,
      *> WORKING-STORAGE SECTION.); in the Procedure Division it is a
      *> section-name followed by the reserved word SECTION.
      *> The test writes a header of each division and shows that the
      *> Procedure Division headers begin sections: PERFORM of a
      *> section-name executes every paragraph of that section and only
      *> that section ("the return is after the last statement of the
      *> last paragraph in procedure-name-1", §1985:VI.6.21.4 GR7,
      *> cite.py: OK).
      *> Derivation: MAIN-PARA performs section S1, whose two paragraphs
      *> S1A and S1B show "S1A" and "S1B" in that order, S2 (the next
      *> section, begun by its own header) is not executed, and control
      *> returns to MAIN-PARA, which shows "M" and stops.
      *> How it can fail: a compiler that does not end S1 at the header
      *> of S2 (it would show S2A) or does not accept the header forms.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB7028SEC.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W      PIC X VALUE "W".
       PROCEDURE DIVISION.
       MAIN-SEC SECTION.
       MAIN-PARA.
           PERFORM S1.
           DISPLAY "M".
           STOP RUN.
       S1 SECTION.
       S1A.
           DISPLAY "S1A".
       S1B.
           DISPLAY "S1B".
       S2 SECTION.
       S2A.
           DISPLAY "S2A".
