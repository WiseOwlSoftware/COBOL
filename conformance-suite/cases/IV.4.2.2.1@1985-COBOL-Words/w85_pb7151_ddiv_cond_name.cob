      *>--- conformance-case
      *> id: w85_pb7151_ddiv_cond_name
      *> rules: [1985-SR-IV.4.2.2.1.1.1-p2, 1985-GR-IV.4.2.2.1.1.1-p1]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:IV.4.2.2.1.1.1 p2: "Condition-names may be defined in
      *> the Data Division" - the paragraph's first arm, which needs
      *> no switch: level-88 condition-names in the Data Division,
      *> tested (true and false) and set.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W85CND.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  WS-CODE     PIC 9 VALUE 2.
           88  CODE-LOW    VALUE 1 THRU 3.
           88  CODE-NINE   VALUE 9.
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF CODE-LOW DISPLAY "LOW TRUE" ELSE DISPLAY "LOW FALSE".
           IF CODE-NINE DISPLAY "NINE TRUE" ELSE DISPLAY "NINE FALSE".
           SET CODE-NINE TO TRUE.
           IF WS-CODE = 9 DISPLAY "CODE=9" ELSE DISPLAY "CODE NOT 9".
           IF CODE-LOW DISPLAY "LOW TRUE" ELSE DISPLAY "LOW FALSE".
           STOP RUN.
