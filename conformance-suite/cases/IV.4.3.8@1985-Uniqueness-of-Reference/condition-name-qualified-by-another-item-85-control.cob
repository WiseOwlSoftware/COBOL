      *>--- conformance-case
      *> id: condition-name-qualified-by-another-item-85-control
      *> rules: [1985-SR-IV.4.3.8.1-L2.4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> The control of condition-name-qualified-by-another-item-85:
      *> the same program without the violation. V is Y, so the
      *> condition is true.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. CNOTHER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  G1.
           05  V PIC X VALUE "Y".
               88  V-ON VALUE "Y".
       01  G2.
           05  W PIC X VALUE "N".
               88  W-ON VALUE "Y".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF V-ON OF V DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
