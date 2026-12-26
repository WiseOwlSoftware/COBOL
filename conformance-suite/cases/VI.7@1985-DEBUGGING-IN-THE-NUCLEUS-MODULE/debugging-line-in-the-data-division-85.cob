      *>--- conformance-case
      *> id: debugging-line-in-the-data-division-85
      *> rules: [1985-SR-VI.7.3-p5]
      *> accept: [85]
      *> source-format: fixed
      *>---
      *> §1985:VI.7.3: "A debugging line is only permitted in the
      *> separately compiled program after the OBJECT-COMPUTER
      *> paragraph." The first debugging line stands after that
      *> paragraph and outside the Procedure Division: it describes
      *> W-DEBUG, which the second one displays. The program is
      *> correct without both lines too. Fails if debugging lines are
      *> permitted in the Procedure Division alone.
       IDENTIFICATION DIVISION.
       PROGRAM-ID. M1203DBGD.
       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SOURCE-COMPUTER. SUITE-COMPUTER WITH DEBUGGING MODE.
       OBJECT-COMPUTER. SUITE-COMPUTER.
       DATA DIVISION.
       WORKING-STORAGE SECTION.
       01  W-PLAIN PIC X(5) VALUE "PLAIN".
      D01  W-DEBUG PIC X(5) VALUE "DEBUG".
       PROCEDURE DIVISION.
       MAIN-P.
           DISPLAY W-PLAIN.
      D    DISPLAY W-DEBUG.
           DISPLAY "END".
           STOP RUN.
