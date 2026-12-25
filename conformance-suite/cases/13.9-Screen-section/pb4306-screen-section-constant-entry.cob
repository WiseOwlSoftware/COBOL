*>--- conformance-case
*> id: pb4306-screen-section-constant-entry
*> rules: [FMT-13.9.2, 2014-FMT-13.9.1, 2002-FMT-13.8.1]
*> accept: {from: 2002}
*> requires: [A.4.2]
*> source-format: free
*> portable: unverified
*>---
*> §2023:13.9.2 prints the screen section as SCREEN SECTION. followed by any number of constant-entry or
*> screen-description-entry; §2014:13.9.1 and §2002:13.8.1 print the same. So 01 K CONSTANT AS 5. is an entry of the
*> section, and it stands before the entry of a screen record and after it. A constant-name of the section is one of
*> the source element: MOVE K TO W moves the literal 5 and MOVE L TO X the literal "Q", so the lines are 5 and Q.
*> Fails if a constant entry of the section draws a syntax error, or if its name is not defined.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. PB4306S.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01 W PIC 9.
       01 X PIC X.
       SCREEN SECTION.
       01 K CONSTANT AS 5.
       01 SCR.
          05 LINE 1 COLUMN 1 VALUE "X".
       01 L CONSTANT AS "Q".
       PROCEDURE DIVISION.
           MOVE K TO W
           MOVE L TO X
           DISPLAY W
           DISPLAY X
           STOP RUN.
