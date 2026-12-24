      *>--- conformance-case
      *> id: suite14-perform-varying-from-nonnumeric
      *> rules: [1985-SR-VI.6.21.3-5, 2002-SR-14.8.27.2-3,
      *>    2014-SR-14.9.27.2-3, SR-14.9.28.3-3]
      *> flag: {kind: syntax, at: {from: 85}}
      *> control: suite14_perform_varying_literals_control
      *> source-format: fixed
      *>---
      *> §2014:14.9.27.2 SR3: "Each literal shall be numeric." The
      *> marked FROM literal of the VARYING phrase is alphanumeric.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W671B26E.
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
<<             FROM "1"
               BY 2
               UNTIL I > 3
               AFTER J
               FROM 2
               BY -1
               UNTIL J < 1
           DISPLAY "SECOND"
           PERFORM S VARYING I FROM 1 BY 2 UNTIL X AFTER J FROM 2 BY -1
               UNTIL J < 1
           STOP RUN.
       S.
           PERFORM SHOW-P.
       SHOW-P.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY I-E " " J-E.
