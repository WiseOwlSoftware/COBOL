      *>--- conformance-case
      *> id: suite14_perform_varying_literals_control
      *> rules: [1985-SR-VI.6.21.3-5, 2002-SR-14.8.27.2-3,
      *>    2014-SR-14.9.27.2-3, SR-14.9.28.3-3, 1985-SR-VI.6.21.3-9,
      *>    2002-SR-14.8.27.2-7, 2014-SR-14.9.27.2-7, SR-14.9.28.3-6]
      *> accept: {from: 85}
      *> source-format: fixed
      *>---
      *> Control of the suite14-perform-varying and
      *> suite14-perform-after tests: each literal of the FROM and BY
      *> phrases is numeric and no BY literal is zero (§2014:14.9.27.2
      *> SR3 and SR7, §1985:VI.6.21.3 SR5 and SR9, §2002:14.8.27.2 SR3
      *> and SR7, §2023:14.9.28.3 SR3 and SR6). In each PERFORM I takes
      *> 1 and 3, and J takes 2 and 1 for each.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. W67548E5.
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
           PERFORM S VARYING I FROM 1 BY 2 UNTIL X AFTER J FROM 2 BY -1
               UNTIL J < 1
           STOP RUN.
       S.
           PERFORM SHOW-P.
       SHOW-P.
           MOVE I TO I-E
           MOVE J TO J-E
           DISPLAY I-E " " J-E.
