      *>--- conformance-case
      *> id: pb6842_report_default_operational_sign_85
      *> rules: [1985-GR-XIII.3.17.4-2]
      *> accept: [85, 2002]
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> kb/Work PB6842, the portable witness of the Report Writer row of pb803_sign_default_representation_85.
      *> §1985:XIII.3.17.4 GR2 (cite.py OK): "A numeric data description entry whose PICTURE contains the character
      *> 'S', but to which no optional SIGN clause applies, has an operational sign, but neither the representation
      *> nor, necessarily, the position of the operational sign is specified by the character 'S'." A report group
      *> item whose PICTURE holds 'S' and that has no SIGN clause therefore has an operational sign: the sum counter
      *> TOT (PIC S999, no SIGN clause) holds the algebraic sum of what it adds.
      *> DERIVATION. WS-A takes -5, -7 and 2 (a signed item with no SIGN clause); the final control footing's counter
      *> sums them: -5 + -7 + 2 = -10. The declarative shows it through the numeric-edited item E (PIC -999), which
      *> gives '-' and the digits of a negative value (§1985:VI.5.9.5 GR6, cite.py OK): "-010". TOT < 0 is true.
      *>   TOT=-010
      *>   NEGATIVE
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB6842B.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT PF1 ASSIGN TO "PB6842B.OUT".
       DATA DIVISION.
       FILE SECTION.
       FD  PF1 REPORT IS R1.
       WORKING-STORAGE SECTION.
       01  WS-A PIC S99 VALUE 0.
       01  E    PIC -999.
       REPORT SECTION.
       RD  R1 CONTROLS ARE FINAL.
       01  D1 TYPE DE LINE PLUS 1.
           02  COLUMN 1 PIC 99 SOURCE WS-A.
       01  CFF TYPE CF FINAL LINE PLUS 1.
           02  TOT COLUMN 1 PIC S999 SUM WS-A.
       PROCEDURE DIVISION.
       DECLARATIVES.
       CFF-USE SECTION.
           USE BEFORE REPORTING CFF.
       CFF-USE-P.
           MOVE TOT TO E
           DISPLAY "TOT=" E
           IF TOT < 0
              DISPLAY "NEGATIVE"
           ELSE
              DISPLAY "NOT-NEGATIVE"
           END-IF.
       END DECLARATIVES.
       MAIN SECTION.
       P0.
           OPEN OUTPUT PF1.
           INITIATE R1.
           MOVE -5 TO WS-A. GENERATE D1.
           MOVE -7 TO WS-A. GENERATE D1.
           MOVE 2 TO WS-A. GENERATE D1.
           TERMINATE R1.
           CLOSE PF1.
           STOP RUN.
