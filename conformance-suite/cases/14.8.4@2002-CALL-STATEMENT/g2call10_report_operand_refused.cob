      *>--- conformance-case
      *> id: g2call10_report_operand_refused
      *> rules: [2002-SR-14.8.4.2-3, 2014-SR-14.9.4.2-3,
      *>    SR-14.9.4.3-3]
      *> flag: {kind: syntax, at: {from: 2002}}
      *> control: g2call10_report_operand_refused-ok
      *> requires: [A.4.11]
      *> source-format: fixed
      *>---
      *> §2002:14.8.4.2 SR3 (§2014:14.9.4.2 SR3, §2023:14.9.4.3 SR3):
      *> "Identifier-2 shall reference an address-identifier or a data
      *> item defined in the file, working-storage, local-storage,
      *> linkage, or communication section" (without the communication
      *> section from 2014). SC is the sum counter of a report section
      *> entry, which "behaves as a data item" (§2002:13.16.52.3 GR1)
      *> of the report section, a section SR3 does not admit. The
      *> control passes W of the working-storage section. Fails if the
      *> sum counter is accepted as identifier-2. The admitted sections
      *> are those of g2call08_operand_sections.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C10M.
       ENVIRONMENT DIVISION.
       INPUT-OUTPUT SECTION.
       FILE-CONTROL.
           SELECT RPF ASSIGN TO "G2C10M.RPT".
       DATA DIVISION.
       FILE SECTION.
       FD RPF REPORT IS RR.
       WORKING-STORAGE SECTION.
       01 W PIC 9(4) VALUE 1.
       REPORT SECTION.
       RD RR CONTROL FINAL PAGE LIMIT 20.
       01 TYPE DETAIL LINE 1.
          05 COLUMN 1 PIC 9(4) SOURCE W.
       01 TYPE CONTROL FOOTING FINAL LINE PLUS 1.
          05 SC COLUMN 1 PIC 9(4) SUM W.
       PROCEDURE DIVISION.
       MAIN-P.
<<         CALL "G2C10S" USING SC
           IF W = 5 DISPLAY "W IS 5" ELSE DISPLAY "W IS NOT 5" END-IF
           STOP RUN.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. G2C10S.
       DATA DIVISION.
       LINKAGE SECTION.
       01 LR PIC 9(4).
       PROCEDURE DIVISION USING LR.
       S1.
           MOVE 5 TO LR
           GOBACK.
       END PROGRAM G2C10S.
       END PROGRAM G2C10M.
