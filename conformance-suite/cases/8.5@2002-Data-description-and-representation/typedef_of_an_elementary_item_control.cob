      *>--- conformance-case
      *> id: typedef_of_an_elementary_item_control
      *> rules: [2002-GR-8.5.3-p4, 2014-GR-8.5.3-p4]
      *> accept: [2002, 2014]
      *> source-format: fixed
      *>---
      *> The control of 2002-GR-8_5_3-p4 (§2002:8.5.3, §2014:8.5.3):
      *> the same type declaration of an elementary item without the
      *> STRONG phrase, which §2002:13.16.56.2 SR1 and
      *> §2014:13.18.58.2 SR1 allow.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. STRTYC.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 MY-TYPE TYPEDEF PIC X(5).
       01 W PIC X(5) VALUE "HELLO".
       PROCEDURE DIVISION.
       M-P.
           DISPLAY W.
           STOP RUN.
