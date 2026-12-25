      *>--- conformance-case
      *> id: GR-14_9_39_4-5
      *> rules: [GR-14.9.39.4-5, GR-14.9.39.1-p1, GR-8.3.2.2.16-p1,
      *>    GR-8.4.4.1-p3, 2014-GR-8.3.1.1.1.16-p1, 2014-GR-12.3.6.3-2,
      *>    2014-GR-12.3.6.3-3, 2014-GR-14.9.35.3-5,
      *>    2002-GR-14.8.35.3-4]
      *> accept: {from: 2002}
      *> source-format: fixed
      *>---
      *> §2023:14.9.39.4 GR5 (§2014:14.9.35.3 GR5, §2002:14.8.35.3 GR4):
      *> "The status of each external switch associated with the
      *> specified mnemonic-name-1 is modified". The format repeats the
      *> phrase "mnemonic-name-1 TO ON or OFF", so SET SW1 TO OFF SW1 TO
      *> ON has two, and the switch ends on; the other way round it ends
      *> off.
      *> Fails if only the first TO phrase of a statement has an effect.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. SWSET5.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           SUITE-SWITCH IS SW1
               ON STATUS IS SW1-ON
               OFF STATUS IS SW1-OFF.
       PROCEDURE DIVISION.
       MAIN-PARA.
           SET SW1 TO ON
           PERFORM SHOW-P
           SET SW1 TO OFF
           PERFORM SHOW-P
           DISPLAY "OFF, THEN ON"
           SET SW1 TO OFF SW1 TO ON
           PERFORM SHOW-P
           DISPLAY "ON, THEN OFF"
           SET SW1 TO ON SW1 TO OFF
           PERFORM SHOW-P
           STOP RUN.
       SHOW-P.
           IF SW1-ON DISPLAY "ON-TRUE" ELSE DISPLAY "ON-FALSE" END-IF
           IF SW1-OFF DISPLAY "OFF-TRUE" ELSE DISPLAY "OFF-FALSE"
           END-IF.
