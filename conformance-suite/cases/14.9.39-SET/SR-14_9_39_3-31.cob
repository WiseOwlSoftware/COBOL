      *>--- conformance-case
      *> id: SR-14_9_39_3-31
      *> rules: [SR-14.9.39.3-31]
      *> accept: {from: 2023}
      *> source-format: fixed
      *> portable: unverified
      *>---
      *> §2023:14.9.39.3 SR31 (SET statement). An output test: the
      *> program must translate and run at 2023 and DISPLAY exactly the
      *> lines its .out holds, the outcome the rule requires. Placed
      *> from the audit's draft, confirmed by
      *> scripts/spec/place_witnesses.py (kb/Work PB4995).
      *> Corrected by hand: the SET statement's numeric-content form is
      *> Format 15, SET CONTENT OF identifier-14 TO ... (§2023:14.9.39.2
      *> Format 15). The value of N3 (PIC 9V99) is shown through an
      *> edited item, since the form a numeric item with an assumed
      *> decimal point takes on the device is the implementor's
      *> (§2023:14.9.11.4 GR1).
000100 IDENTIFICATION DIVISION.
000200 PROGRAM-ID. SETFFZ.
000300 DATA DIVISION.
000400 WORKING-STORAGE SECTION.
000500 01 N1 PIC 9(3).
000600 01 N2 PIC 9(3).
000700 01 N3 PIC 9V99.
000710 01 E3 PIC 9.99.
       01  N1-E PIC ZZ9.
       01  N2-E PIC ZZ9.
000800 PROCEDURE DIVISION.
000900     SET CONTENT OF N1 TO FARTHEST-FROM-ZERO
001000     SET CONTENT OF N2 TO NEAREST-TO-ZERO
001100     SET CONTENT OF N3 TO NEAREST-TO-ZERO
           MOVE N1 TO N1-E
001200     DISPLAY N1-E
           MOVE N2 TO N2-E
001300     DISPLAY N2-E
001400     MOVE N3 TO E3
001410     DISPLAY E3
001500     STOP RUN.
