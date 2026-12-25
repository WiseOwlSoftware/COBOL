      *>--- conformance-case
      *> id: 1985-GR-VI_4_5_4-10-move-85
      *> rules: [1985-GR-VI.4.5.4-10]
      *> flag: {kind: syntax, at: [85], why: "the statement is in the
      *>    text"}
      *> control: 1985-GR-VI_4_5_4-10-control-85
      *> source-format: fixed
      *>---
      *> §1985:VI.4.5.4 GR10: "Class-name-1 can be referenced only in a
      *> class condition." The marked MOVE statement references the
      *> class-name HX.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. P10CTL.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           CLASS HX IS "ABCDEF".
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  A PIC X(4) VALUE "FACE".
       01  B PIC X(4) VALUE "FACT".
       PROCEDURE DIVISION.
       MAIN-PARA.
           IF A IS HX DISPLAY A " IN" ELSE DISPLAY A " OUT".
           IF B IS HX DISPLAY B " IN" ELSE DISPLAY B " OUT".
<<         MOVE HX TO B.
           DISPLAY B.
           STOP RUN.
