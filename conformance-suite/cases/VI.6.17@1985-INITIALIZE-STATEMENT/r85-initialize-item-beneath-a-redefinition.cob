      *>--- conformance-case
      *> id: r85-initialize-item-beneath-a-redefinition
      *> rules: [1985-GR-VI.6.17.4-4]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.6.17.4 GR4: "However, a receiving area identifier may
      *> itself have a REDEFINES clause or be subordinate to a data
      *> item with a REDEFINES clause."
      *> HN is subordinate to HR, which redefines HO: INITIALIZE HN
      *> sets it to zero and leaves the character behind it.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P85IZRD.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  HO PIC X(2) VALUE "AB".
       01  HR REDEFINES HO.
           05  HN PIC 9.
           05  HM PIC X.
       PROCEDURE DIVISION.
       P1.
           INITIALIZE HN.
           DISPLAY HO.
           INITIALIZE HR.
           DISPLAY "[" HO "]".
           STOP RUN.
