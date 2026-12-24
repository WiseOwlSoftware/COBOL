      *>--- conformance-case
      *> id: suite14-perform-varying-by-zero
      *> rules: [1985-SR-VI.6.21.3-9, 2002-SR-14.8.27.2-7,
      *>    2014-SR-14.9.27.2-7, SR-14.9.28.3-6]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: suite14_perform_varying_literals_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.27.2 SR7: "The literal in the BY phrase shall not
      *> be zero." The marked BY phrase is that of the VARYING phrase.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W5BD84D3.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  I PIC S9.
           88  X VALUES ARE 4 THROUGH 9.
       01  J PIC S9.
       01  I-E PIC Z.
       01  J-E PIC Z.
       PROCEDURE DIVISION.
       MAIN-P.
           PERFORM SHOW-P
               VARYING I
               FROM 1
               BY 2
               UNTIL I > 3
               AFTER J
               FROM 2
               BY -1
               UNTIL J < 1
           DISPLAY "SECOND"
<<         PERFORM S VARYING I FROM 1 BY 0 UNTIL X AFTER J FROM 2 BY -1
               UNTIL J < 1
           STOP RUN.
       S.
           PERFORM SHOW-P.
       SHOW-P.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY I-E " " J-E.
