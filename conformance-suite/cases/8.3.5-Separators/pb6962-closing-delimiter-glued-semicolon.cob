      *>--- conformance-case
      *> id: pb6962-closing-delimiter-glued-semicolon
      *> rules: [SR-8.3.5-6, 1985-SR-IV.4.2.1-6, 2014-SR-8.3.2-6]
      *> source-format: fixed
      *>---
      *> kb/Work PB6962 - a closing pseudo-text delimiter is followed by
      *> a separator. §1985:IV.4.2.1 SR6 (cite.py --check: OK) and
      *> §2023:8.3.5 SR6 (OK) name the comma, but a comma or semicolon
      *> is a separator only "immediately followed by a space"
      *> (§1985:IV.4.2.1 SR2, OK). In ==X== BY ==Y==;==Z== the semicolon
      *> is followed by the opening delimiter, so it is no separator and
      *> the closing delimiter is followed by none: COBOL2573.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6962SE.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  XX  PIC X VALUE "A".
       PROCEDURE DIVISION.
       MAIN-PARA.
           REPLACE ==XX== BY ==YY==;==ZZ== BY ==WW==.
           DISPLAY "X".
           STOP RUN.
