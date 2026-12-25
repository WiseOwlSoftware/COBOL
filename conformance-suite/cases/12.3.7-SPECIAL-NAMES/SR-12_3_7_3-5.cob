      *>--- conformance-case
      *> id: SR-12_3_7_3-5
      *> rules: [SR-12.3.7.3-5, GR-12.3.7.4-2, GR-12.3.7.4-3,
      *>    SR-8.8.4.6.1-p1, SR-14.9.39.3-5, GR-14.9.39.4-5,
      *>    GR-8.3.2.2.16-p1, 2014-SR-12.3.6.2-5, 2014-FMT-12.3.6.1,
      *>    2014-FMT-13.2.1, 2014-FMT-13.5.1, 2014-FMT-14.9.35.1,
      *>    2014-GR-12.3.6.3-2, 2014-GR-12.3.6.3-3,
      *>    2014-SR-8.8.4.1.5-p1, 2002-SR-12.2.6.2-5,
      *>    2002-GR-12.2.6.3-2, 2002-GR-12.2.6.3-3,
      *>    2002-SR-8.8.4.1.5-p1, 2014-GR-8.3.1.1.1.5-p1,
      *>    2002-GR-8.3.1.1.1.6-p1, FMT-14.9.39.2, GR-14.9.39.1-p1,
      *>    GR-8.3.2.2.4-p1, 2002-SR-14.8.35.2-5, 2014-SR-14.9.35.2-5,
      *>    2014-GR-8.3.1.1.1.16-p1]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:12.3.7.3 SR5: "Mnemonic-name-1 may be specified only in
      *> a SET statement", and §2023:14.9.39.4 GR5: after SET
      *> mnemonic-name-1 TO ON the condition-name of the on status is
      *> true, after TO OFF that of the off status. The two
      *> condition-names of a switch are its two statuses, so one is
      *> true when the other is false.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSET.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW1
               ON STATUS IS SW1-ON
               OFF STATUS IS SW1-OFF.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW1 TO ON
           IF SW1-ON AND NOT SW1-OFF
               DISPLAY "SWITCH ON"
           ELSE
               DISPLAY "SWITCH NOT ON"
           END-IF
           SET SW1 TO OFF
           IF SW1-OFF AND NOT SW1-ON
               DISPLAY "SWITCH OFF"
           ELSE
               DISPLAY "SWITCH NOT OFF"
           END-IF
           STOP RUN.
