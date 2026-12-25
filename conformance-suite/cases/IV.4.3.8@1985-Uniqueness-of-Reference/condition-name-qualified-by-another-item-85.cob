      *>--- conformance-case
      *> id: condition-name-qualified-by-another-item-85
      *> rules: [1985-SR-IV.4.3.8.1-L2.4]
      *> flag: {kind: syntax, at: [85]}
      *> control: condition-name-qualified-by-another-item-85-control
      *> source-format: fixed
      *>---
      *> §1985:IV.4.3.8.1 SRL2.4: "each qualifier must be the name
      *> associated with a level indicator, the name of a group item to
      *> which the item being qualified is subordinate, or the name of
      *> the conditional variable with which the condition-name being
      *> qualified is associated." V-ON is a condition-name of V. W,
      *> its qualifier in the marked line, is the conditional variable
      *> of another condition-name.
      *> Fails if a condition-name that is unique is found by its name
      *> alone and its qualifier is not checked.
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
<<         IF V-ON OF W DISPLAY "ON" ELSE DISPLAY "OFF".
           STOP RUN.
